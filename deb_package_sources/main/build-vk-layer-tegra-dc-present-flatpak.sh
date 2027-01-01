#!/bin/bash
# Regenerates the flatpak bundle shipped by vk-layer-tegra-dc-present in
# opt/switchroot/flatpak/ from the host copy of the layer. Run this after updating
# usr/lib/aarch64-linux-gnu/libVkLayer_tegra_dc_present.so or the layer json.
# Requires flatpak and ostree. Building does not need an aarch64 machine or runtime.
#
# Like org.freedesktop.Platform.GL.nvidia-tegra-32-3-1 in switch-flatpak, this is a GL
# extension on branch 1.4, which every org.freedesktop.Platform runtime accepts. The GL
# extension point also merges vulkan/implicit_layer.d, so the layer is picked up by
# the Vulkan loader of any app without needing a bundle per runtime version (the
# VulkanLayer extension point only accepts the runtime's own branch).
set -e
umask 022

ARCH=${ARCH:-aarch64}
NAME=VK_LAYER_TEGRA_dc_present
ID=org.freedesktop.Platform.GL.$NAME
BRANCH=1.4
RUNTIME_BRANCH=1.6

PKG="$(dirname "$(readlink -f "$0")")/vk-layer-tegra-dc-present"
LIB=$PKG/usr/lib/aarch64-linux-gnu/libVkLayer_tegra_dc_present.so
JSON=$PKG/usr/share/vulkan/implicit_layer.d/VkLayer_tegra_dc_present.json
OUT=${OUT:-$PKG/opt/switchroot/flatpak}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$OUT" "$work/tree/files/lib" "$work/tree/files/vulkan/implicit_layer.d"
rm -f "$OUT"/org.freedesktop.Platform.*.flatpak

install -m755 "$LIB" "$work/tree/files/lib/"
# GL extensions are mounted at /usr/lib/<arch>-linux-gnu/GL/<name> inside the sandbox
sed "s#\"library_path\": \"[^\"]*\"#\"library_path\": \"/usr/lib/$ARCH-linux-gnu/GL/$NAME/lib/libVkLayer_tegra_dc_present.so\"#" \
	"$JSON" > "$work/tree/files/vulkan/implicit_layer.d/VkLayer_tegra_dc_present.json"
cat > "$work/tree/metadata" <<-META
	[Runtime]
	name=$ID
	runtime=org.freedesktop.Platform/$ARCH/$RUNTIME_BRANCH
	sdk=org.freedesktop.Sdk/$ARCH/$RUNTIME_BRANCH

	[ExtensionOf]
	ref=runtime/org.freedesktop.Platform/$ARCH/$RUNTIME_BRANCH
	runtime=org.freedesktop.Platform/$ARCH/$RUNTIME_BRANCH
META

ostree init --repo="$work/repo" --mode=archive-z2
flatpak build-export --arch="$ARCH" --runtime "$work/repo" "$work/tree" "$BRANCH"
flatpak build-bundle --arch="$ARCH" --runtime "$work/repo" "$OUT/$ID.flatpak" "$ID" "$BRANCH"
