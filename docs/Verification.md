# LearnMetal 实测报告

[返回课程](../README.md) · [复跑命令](../README.md#验证全部示例) · [OpenGL ES 对照表](Curriculum.md)

验证使用 [c4e179e](https://github.com/zhangsirong/LearnMetal/commit/c4e179eda4f8feda854570efa7ec968db1d51f97) 的应用、资源和脚本，Xcode 27.3 (27C47)。
三个目标分别构建并启动 Debug 应用，运行日志均确认启用了 Metal API Validation。
原生 Mac 与 iPhone 另外完成了 Release 构建。下表的运行数据均来自 Debug。

| 运行目标 | 系统 | 课程 | 附加检查 | 单课最多差异像素 | 逐课记录 |
| --- | --- | ---: | ---: | ---: | --- |
| Mac，Apple M2 Pro，macOS SDK | macOS 26.7.3 | 82/82 | 7/7 | 88 | [macOS.json](validation/macOS.json) |
| iPhone 15 Pro Max 真机，A17 Pro | iOS 26.5 | 82/82 | 7/7 | 0 | [iphone.json](validation/iphone.json) |
| iPad Pro 11 英寸 (M5) 模拟器 | iPadOS 27.3 | 82/82 | 7/7 | 88 | [ipad-simulator.json](validation/ipad-simulator.json) |

## 怎样验证一课

1. [验证画布](../LearnMetal/Validation/Verify.swift) 逐课创建渲染器，固定画布为 320 × 320。
   第 0.38 秒的画面使用应用的 [Frame.draw](../LearnMetal/Core/Frame.swift) 绘制到 MTKView 的 drawable。
   [读回代码](../LearnMetal/Validation/Capture.swift) 在同一个命令缓冲中追加 blit，提交呈现，等 GPU 完成并检查状态，再从共享缓冲区导出 PNG。
2. [课程断言](../LearnMetal/Validation/Checks.swift) 检查绘制通道与前景。01 单独检查清屏色，其他课要求有超过 500 个像素与左上角底色存在明显差异。
   再用同一渲染器离屏绘制第 1.20 秒。31 个静态示例要求两帧 RGB 完全相同，51 个动画示例要求至少 121 个像素有通道变化超过 3。
3. [验证脚本](../scripts/verify.sh) 从每次运行的独立目录取回结果。Mac 端的 [Compare.swift](../scripts/Compare.swift) 检查平台、课号、检查项、错误和文件，解码两组 PNG。
   任一 RGB 通道相差超过 20 计为一个差异像素。一课达到 1,536 个差异像素（1.5%）即失败。
4. JSON 由每次的 `report.json` 和 `difference.json` 合并，补充了运行目标、源码提交和验证层状态。
   每课的 `passes` 为编码顺序，`foreground` 为前景像素数，`animation` 为动画两帧差异，`baselineChangedPixels` 为与基准图的差异。

基准取自先前独立运行的 [iPhone 15 Pro Max 输出](../CourseData/Previews)，只用于目录缩略图和主机对比，课程绘制不读取这些图。
复跑 iPhone 时 82 个文件逐字节相同。[Mac 的 82 张图](mac) 和 iPad 模拟器的结果各有 190 个像素超过容差，单课最大值都出现在第 80 课，约占画面的 0.086%。
作为反向检查，在临时副本中用第 01 课的清屏图覆盖 02 的三角形，比较器报告 12,800 个差异像素并以失败退出。

## 行为检查

| 课程 | 具体检查 |
| --- | --- |
| 02–07、11 | 图元面积、颜色与插值，03 和 04 的普通绘制与索引绘制逐像素相同，滑块两端纹理不同 |
| 17、23–30 | 相机移动与复位，风车的塔身和叶片都有索引 |
| 31–35、37、41 | 深度遮挡、模板描边、剔除方向、Sobel 输出、动态缓冲和 4× MSAA 解析 |
| 44–47、49–51、54–55、74、81 | 阴影图数量、切线空间法线、泛光层数、G-buffer、环境积分 |
| 58–70 | 拖动、关卡切换、碰撞、粒子、后处理、道具、音效开关、胜负和重开 |
| 71–72 | 交换两侧绘制顺序后，普通混合左右相差 10,574 个像素，加权透明为 0，三个目标一致 |
| 79–80 | 曲线缓冲区隔离、波场迭代 22 步以及回退时间后重算的一致性 |

每个目标另有 7 组检查，覆盖目录与首尾边界、宽窄布局、暂停与继续、视锥六个面、改变尺寸与释放资源、游戏状态和[原生界面](../LearnMetal/Validation/InterfaceTests.swift)。
原生界面检查包含目录预览、画布配置、滑块绑定、翻课和暂停状态。iOS 还会核对单击、双击、拖动和滚动的手势设置。

另在 Mac 窗口操作了空格、右箭头、Esc 和点击选课，在 iPad 模拟器检查过目录和 11 的滑块布局。
iPad 只测了模拟器。音效检查覆盖解码、时长和开关，未试听扬声器。
自动化检查没有逐课模拟手指操作，也没有测量持续帧率或功耗。
