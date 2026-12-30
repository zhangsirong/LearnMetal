#!/bin/bash
# 在真实应用中运行整套课程，每次单独保存日志和读回图。
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
run=$(mktemp -d "$PWD/build/verify.XXXXXX")
frames="$run/frames"
bundle="com.zhangsirong.LearnMetal"
token=$(uuidgen)
mode=${1:-}
echo "输出目录 $run"
trap 'echo "验证没有完成，请检查 $run 中的日志。" >&2' ERR

case "$mode" in
  --mac)
    platform=macOS
    destination="platform=macOS,arch=$(uname -m)"
    product=Debug
    signing=(CODE_SIGN_IDENTITY=-)
    ;;
  --device)
    : "${DEVICE_ID:?请指定真机 UDID}"
    : "${DEVELOPMENT_TEAM:?请指定本地开发团队}"
    platform=iOS
    destination="platform=iOS,id=$DEVICE_ID"
    product=Debug-iphoneos
    signing=("DEVELOPMENT_TEAM=$DEVELOPMENT_TEAM")
    xcrun devicectl list devices --json-output "$run/devices.json" >/dev/null
    python3 - "$run/devices.json" "$DEVICE_ID" <<'PY'
import json, sys
devices = json.load(open(sys.argv[1]))["result"]["devices"]
matches = [d for d in devices if d["hardwareProperties"].get("udid") == sys.argv[2]]
if len(matches) != 1 or matches[0]["hardwareProperties"].get("reality") != "physical":
    sys.exit("请提供已配对真机的完整 UDID")
d = matches[0]
print(d["hardwareProperties"]["marketingName"], d["deviceProperties"].get("osVersionNumber"))
PY
    ;;
  --simulator)
    : "${SIMULATOR_ID:?请指定已启动的模拟器 UDID}"
    platform="iOS Simulator"
    destination="platform=iOS Simulator,id=$SIMULATOR_ID"
    product=Debug-iphonesimulator
    signing=(ONLY_ACTIVE_ARCH=YES)
    xcrun simctl bootstatus "$SIMULATOR_ID" -b > "$run/boot.log"
    ;;
  *)
    echo '用法：scripts/verify.sh --mac | --device | --simulator' >&2
    exit 2
    ;;
esac

derived="$PWD/build/$product"
app="$derived/Build/Products/$product/LearnMetal.app"
build=(xcodebuild -project LearnMetal.xcodeproj -scheme LearnMetal -configuration Debug
       -destination "$destination" -derivedDataPath "$derived" "${signing[@]}" build)
pgrep -lx xcodebuild || echo "pgrep exit=$?"
if command -v axbuild >/dev/null 2>&1; then
    helper=$(command -v axbuild)
    "$helper" --help > "$run/axbuild-help.txt" 2>&1
    "$helper" "${build[@]}" > "$run/build.jsonl" 2>&1
    python3 - "$run" <<'PY'
import json, pathlib, shutil, sys
folder = pathlib.Path(sys.argv[1])
for line in (folder / "build.jsonl").read_text().splitlines():
    if not line.startswith("{"):
        continue
    event = json.loads(line)
    if event.get("event") == "run":
        shutil.copyfile(pathlib.Path(event["path"]) / event["log"], folder / "build.log")
        break
PY
else
    "${build[@]}" > "$run/build.log" 2>&1
fi

status=0
case "$mode" in
  --mac)
    MTL_DEBUG_LAYER=1 "$app/Contents/MacOS/LearnMetal" --verify "$frames" \
      > "$run/runtime.log" 2>&1 || status=$?
    ;;
  --device)
    xcrun devicectl device install app --device "$DEVICE_ID" "$app" > "$run/install.log" 2>&1
    DEVICECTL_CHILD_MTL_DEBUG_LAYER=1 xcrun devicectl device process launch --timeout 180 \
      --device "$DEVICE_ID" --terminate-existing --console "$bundle" -- --verify "$token" \
      > "$run/runtime.log" 2>&1 || status=$?
    xcrun devicectl device copy from --device "$DEVICE_ID" --domain-type appDataContainer \
      --domain-identifier "$bundle" --source "Documents/$token" --destination "$frames" \
      > "$run/transfer.log" 2>&1
    ;;
  --simulator)
    xcrun simctl install "$SIMULATOR_ID" "$app"
    SIMCTL_CHILD_MTL_DEBUG_LAYER=1 xcrun simctl launch --terminate-running-process \
      --console "$SIMULATOR_ID" "$bundle" --verify "$token" > "$run/runtime.log" 2>&1 || status=$?
    data=$(xcrun simctl get_app_container "$SIMULATOR_ID" "$bundle" data)
    cp -R "$data/Documents/$token" "$frames"
    ;;
esac

if [[ $status != 0 ]] || grep -Eq '^(FAIL|.*[Ff]ailed assertion)|GPU Fault|Command buffer execution failed' "$run/runtime.log"; then
    tail -20 "$run/runtime.log" >&2
    exit 1
fi
xcrun swiftc -O scripts/Compare.swift -o "$run/Compare"
"$run/Compare" "$frames" "$platform" CourseData/Previews
