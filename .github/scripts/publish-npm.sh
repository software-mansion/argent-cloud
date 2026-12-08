#!/usr/bin/env bash
# Publish the npm packages a release carries (.github/workflows/publish-npm.yml).
#
#   .github/scripts/publish-npm.sh <assets dir> <tag>
#
# <assets dir> holds the release's npm-*.tgz and SHA256SUMS. Everything is
# checked before the first publish:
#   - every npm-*.tgz that SHA256SUMS lists is there and matches, and none is
#     unlisted;
#   - every package is at the tag's version and sets no publishConfig;
#   - argent-cloud's optional dependencies are exactly the platform packages
#     here, at that version;
#   - npm has none of them at that version with other contents, and none at a
#     newer version (npm refuses to move `latest` back).
# Then the platform packages (@swmansion/argent-cloud-<platform>) are
# published first and argent-cloud last, so it never names a package that is
# not there yet. A version npm already has from this very tarball is skipped
# (a rerun, or a release published by hand). A published version is never
# replaced.
#
# NPM_REGISTRY overrides https://registry.npmjs.org/ (tests).
set -euo pipefail

usage="usage: publish-npm.sh <assets dir> <tag>"
dir="${1:?$usage}"
tag="${2:?$usage}"
version="${tag#v}"
registry="${NPM_REGISTRY:-https://registry.npmjs.org/}"

fail() {
	echo "publish-npm.sh: $*" >&2
	exit 1
}

# Absolute: npm reads a relative a/b.tgz as the GitHub repository a/b.tgz.
dir="$(cd "$dir" && pwd)" || fail "cannot open $dir"
sums="$dir/SHA256SUMS"
[[ -f "$sums" ]] || fail "$sums is missing"

sha256_of() {
	if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1
}

# Checksums: what SHA256SUMS lists is here and matches, and nothing else is.
listed="$(awk '{ sub(/^\*/, "", $2); print $2 }' "$sums" | grep '^npm-.*\.tgz$' | sort || true)"
present="$(cd "$dir" && find . -maxdepth 1 -name 'npm-*.tgz' -exec basename {} \; | sort)"
[[ -n "$listed" ]] || fail "SHA256SUMS lists no npm-*.tgz"
[[ "$listed" == "$present" ]] || fail "the npm-*.tgz here ($(echo $present)) differ from those SHA256SUMS lists ($(echo $listed))"
while read -r file; do
	expected="$(awk -v name="$file" '$2 == name || $2 == "*" name { print $1 }' "$sums")"
	[[ "$(sha256_of "$dir/$file")" == "$expected" ]] || fail "$file does not match its SHA256SUMS entry"
done <<<"$listed"

# Manifests.
main=""
declare -A tarball_of=()
while read -r file; do
	manifest="$(tar -xzOf "$dir/$file" package/package.json)" || fail "$file has no package/package.json"
	name="$(jq -er .name <<<"$manifest")" || fail "$file has no name"
	[[ "$(jq -r .version <<<"$manifest")" == "$version" ]] || fail "$file is not version $version"
	jq -e 'has("publishConfig") | not' <<<"$manifest" >/dev/null || fail "$name sets publishConfig"
	jq -e '.private != true' <<<"$manifest" >/dev/null || fail "$name is private"
	[[ -z "${tarball_of[$name]:-}" ]] || fail "$name appears twice"
	tarball_of[$name]="$dir/$file"
	if [[ "$name" == argent-cloud ]]; then main="$manifest"; fi
done <<<"$listed"
[[ -n "$main" ]] || fail "no argent-cloud package"

platforms=()
while IFS=$'\t' read -r name wanted; do
	[[ "$name" != argent-cloud ]] || fail "argent-cloud depends on itself"
	[[ "$wanted" == "$version" ]] || fail "argent-cloud depends on $name@$wanted, not $version"
	[[ -n "${tarball_of[$name]:-}" ]] || fail "argent-cloud depends on $name, which this release does not carry"
	platforms+=("$name")
done < <(jq -r '.optionalDependencies // {} | to_entries[] | "\(.key)\t\(.value)"' <<<"$main")
[[ ${#platforms[@]} -gt 0 ]] || fail "argent-cloud has no platform packages"
[[ ${#platforms[@]} -eq $((${#tarball_of[@]} - 1)) ]] || fail "this release carries packages argent-cloud does not depend on"

# The integrity npm has for <name>@<version>, or nothing when npm does not
# have that version; fails on any other answer.
published_integrity() {
	local out
	if out="$(npm view "$1@$version" dist.integrity --registry "$registry" 2>&1)"; then
		[[ -z "$out" || "$out" == sha512-* ]] || fail "unexpected answer looking up $1@$version: $out"
		echo "$out"
	elif [[ "$out" == *E404* ]]; then
		echo ""
	else
		fail "could not look up $1@$version: $out"
	fi
}

# npm's `latest` for <name>, or nothing for a package npm does not have yet;
# fails on any other answer.
latest_version() {
	local out
	if out="$(npm view "$1" dist-tags.latest --registry "$registry" 2>&1)"; then
		echo "$out"
	elif [[ "$out" == *E404* ]]; then
		echo ""
	else
		fail "could not look up $1: $out"
	fi
}

# Registry: nothing conflicts.
prerelease=false
if [[ "$version" == *-* ]]; then prerelease=true; fi
to_publish=()
for name in "${platforms[@]}" argent-cloud; do
	tarball="${tarball_of[$name]}"
	integrity="sha512-$(openssl dgst -sha512 -binary "$tarball" | openssl base64 -A)"
	published="$(published_integrity "$name")"
	if [[ -z "$published" ]]; then
		latest="$(latest_version "$name")"
		if [[ "$prerelease" == false && -n "$latest" && "$latest" != "$version" &&
			"$(printf '%s\n%s\n' "$latest" "$version" | sort -V | tail -n1)" == "$latest" ]]; then
			fail "npm's latest $name is $latest, newer than $version; publish $version by hand under another dist-tag"
		fi
		to_publish+=("$name")
	elif [[ "$published" == "$integrity" ]]; then
		echo "$name@$version is already published from this tarball"
	else
		fail "npm already has a different $name@$version; a published version is never replaced"
	fi
done

# A prerelease goes under `next`. A release takes npm's default, `latest`,
# which npm refuses to move to a version older than the current one.
tag_args=()
if [[ "$prerelease" == true ]]; then tag_args=(--tag next); fi

for name in "${to_publish[@]}"; do
	npm publish "${tarball_of[$name]}" --access public --registry "$registry" "${tag_args[@]}"
	echo "published $name@$version"
done
