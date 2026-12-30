# LearnMetal

用 Swift 和 Metal 实现 [LearnOpenGLES](https://github.com/zhangsirong/LearnOpenGLES) 的 **8 章、16 组、82 个示例**。
从清屏、三角形和纹理开始，一直做到级联阴影、基于物理的渲染、二维游戏和计算着色器。
每课都有真机图、练习、Swift 源码和对应的 [LearnOpenGL](https://learnopengl.com/) 教程。

[运行项目](#运行项目) · [逐课看图](#逐课看图) · [对照原版](docs/Curriculum.md) · [验证全部示例](#验证全部示例) · [实测报告](docs/Verification.md)

| 章节 | 课号 | 从这里开始 |
| --- | --- | --- |
| 入门 | 01–17 | [图元与着色器](#lesson-01) · [纹理与变换](#lesson-08) · [三维空间与摄像机](#lesson-13) |
| 光照 | 18–27 | [材质与贴图](#lesson-18) · [光源与场景](#lesson-23) |
| 模型加载 | 28–30 | [从 OBJ 线框到风车动画](#lesson-28) |
| 高级 OpenGL | 31–41 | [测试与混合](#lesson-31) · [数据与绘制](#lesson-37) |
| 高级光照 | 42–51 | [阴影与表面](#lesson-42) · [多遍渲染](#lesson-48) |
| PBR | 52–55 | [材质与环境光](#lesson-52) |
| 实战 | 56–70 | [调试与文字](#lesson-56) · [星港巡航](#lesson-58) |
| 技术专题 | 71–82 | [透明与骨骼](#lesson-71) · [场景与曲面](#lesson-74) · [并行计算与光照](#lesson-80) |

## 运行项目

1. 在 Xcode 打开 [LearnMetal.xcodeproj](LearnMetal.xcodeproj)，选择 **LearnMetal**。
2. Mac 选 **My Mac**。iPhone 或 iPad 选支持 Metal 的设备，真机运行时在 Signing & Capabilities 选择自己的开发团队。
3. 按 **⌘R** 进入课程目录。点“章节”快速跳转，进入一课后可以连续翻页。调试指定示例时，可在 Scheme 的 Run → Arguments 中添加 `--lesson 17`。

部署目标为 iOS / iPadOS 17 和 macOS 14。工程使用 Xcode 16 的同步文件夹格式，需要安装 Metal 编译工具。
iPhone 和 iPad 使用 [UIKit 的 UIView 和 UIViewController](LearnMetal/UI/iOS.swift)。
Mac 使用 [AppKit 的 NSView 和 NSViewController](LearnMetal/UI/macOS.swift) 和 macOS SDK。
两端共享 [MTKView 画布](LearnMetal/UI/Canvas.swift)、Swift 渲染器和 MSL 着色器。
运行课程所需的纹理、模型和关卡均在包内，打开原文链接才需要联网。

| 操作 | 触摸、鼠标与键盘 |
| --- | --- |
| 翻课、返回目录 | “上一课”“下一课”和返回按钮，或 ←、→、Esc |
| 暂停、继续 | 动画课右上角的按钮，或空格 |
| 11 纹理混合 | 拖动滑块，左端为木箱，右端为笑脸 |
| 17、23–27 相机 | 拖动、滚轮或触控板滚动，双击复位。27 调整方位与半径 |
| 58–70 星港巡航 | 横向拖动接球。61 轻触切换布局，68 起轻触开关音效，结束后轻触重开 |

## 怎么读代码

第一次可以从 **03 和 04** 开始。先看两张完全相同的矩形，再看
[顶点数组](LearnMetal/Lessons/GettingStarted.swift) 与 [Mesh.draw](LearnMetal/Core/Geometry.swift)。
前者提交六个顶点，后者用六个索引复用四个顶点。把索引数量改成三，能预测哪半块会消失吗？

- [Frame.draw](LearnMetal/Core/Frame.swift) 按课号选择绘制函数。追踪一次绘制时，先看颜色与深度附件，再看管线、资源绑定和绘制命令。
- [Studio](LearnMetal/Core/Studio.swift) 按课缓存纹理、网格和管线。顶点与常量的布局见 [Geometry.swift](LearnMetal/Core/Geometry.swift) 和 [Common.h](LearnMetal/Shaders/Common.h)。
- [Common.metal](LearnMetal/Shaders/Common.metal) 中的 `transform` 读取顶点，`fullscreen` 用一个大三角形覆盖屏幕。Metal 的归一化深度范围是 0 到 1。投影、阴影比较和视锥近平面都要采用相同约定。
- 原教程的“高级 OpenGL”沿用章节名。39 用 `vertex_id` 展开图元，72 用两个颜色附件做独立混合，78 在 CPU 细分网格，80 用计算内核交替读写两张纹理。

## 逐课看图

以下 [82 张图](CourseData/Previews) 来自 iPhone 15 Pro Max 的 Metal 渲染结果。
每张图为 320 × 320，动画取第 0.38 秒。点击查看原图。
同一张预览也用于课程目录，打开课程后由 GPU 实时绘制。

<a id="lesson-01"></a>

### 入门 · 图元与着色器

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/01.png"><img src="CourseData/Previews/01.png" width="160" alt="01 第一个窗口"></a></td>
  <td>
    <strong>01 第一个窗口</strong> · <a href="https://learnopengl.com/Getting-started/Hello-Window">Hello Window</a><br><br>
    <strong>MTLRenderPassDescriptor · .clear</strong>　这次没有顶点和片元函数。颜色附件的 loadAction 设为 clear，编码器结束并提交后，整块画布变绿。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L6">Swift</a> · <a href="docs/mac/01.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/02.png"><img src="CourseData/Previews/02.png" width="160" alt="02 第一个三角形"></a></td>
  <td>
    <strong>02 第一个三角形</strong> · <a href="https://learnopengl.com/Getting-started/Hello-Triangle">Hello Triangle</a><br><br>
    <strong>MTLBuffer · drawPrimitives</strong>　顶点缓冲里只有三个位置。顶点函数用 vertex_id 读取位置，光栅器在三角形内产生片元。把顶角的 y 改成 1，观察顶角与视口上沿的关系。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L22">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L3">transform</a> · <a href="LearnMetal/Core/Geometry.swift#L99">Mesh</a> · <a href="docs/mac/02.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/03.png"><img src="CourseData/Previews/03.png" width="160" alt="03 用六个顶点画矩形"></a></td>
  <td>
    <strong>03 用六个顶点画矩形</strong> · <a href="https://learnopengl.com/Getting-started/Hello-Triangle">Hello Triangle</a><br><br>
    <strong>三角形列表 · 六个顶点</strong>　把矩形拆成两个三角形，用 drawPrimitives 一次提交六个顶点。找出重复出现的对角线端点。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L23">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L3">transform</a> · <a href="LearnMetal/Core/Geometry.swift#L99">Mesh</a> · <a href="docs/mac/03.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/04.png"><img src="CourseData/Previews/04.png" width="160" alt="04 用索引画矩形"></a></td>
  <td>
    <strong>04 用索引画矩形</strong> · <a href="https://learnopengl.com/Getting-started/Hello-Triangle">Hello Triangle</a><br><br>
    <strong>UInt32 · drawIndexedPrimitives</strong>　用 drawIndexedPrimitives 提交六个索引，复用四个顶点。与上一课的像素逐一相同，顶点缓冲更小。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L27">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L3">transform</a> · <a href="LearnMetal/Core/Geometry.swift#L99">Mesh</a> · <a href="docs/mac/04.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/05.png"><img src="CourseData/Previews/05.png" width="160" alt="05 两种三角形"></a></td>
  <td>
    <strong>05 两种三角形</strong> · <a href="https://learnopengl.com/Getting-started/Hello-Triangle">Hello Triangle</a><br><br>
    <strong>lineStrip · triangle</strong>　左侧用闭合折线勾出橙色轮廓，右侧填充黄色三角形。将左边改成 triangle，观察颜色是否改变。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L28">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L3">transform</a> · <a href="docs/mac/05.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/06.png"><img src="CourseData/Previews/06.png" width="160" alt="06 随时间变色"></a></td>
  <td>
    <strong>06 随时间变色</strong> · <a href="https://learnopengl.com/Getting-started/Shaders">Shaders</a><br><br>
    <strong>setVertexBytes · 正弦函数</strong>　只改变传给顶点函数的 tint，绿色通道为 0.5 + 0.5 × sin(t)。暂停检查颜色能否保持不变。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L37">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L3">transform</a> · <a href="docs/mac/06.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/07.png"><img src="CourseData/Previews/07.png" width="160" alt="07 三色渐变"></a></td>
  <td>
    <strong>07 三色渐变</strong> · <a href="https://learnopengl.com/Getting-started/Shaders">Shaders</a><br><br>
    <strong>stage_in · 重心插值</strong>　上蓝、左绿、右红。顶点着色器给出三个端点的颜色，三角形内部的颜色来自光栅化插值。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L38">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L3">transform</a> · <a href="docs/mac/07.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-08"></a>

### 入门 · 纹理与变换

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/08.png"><img src="CourseData/Previews/08.png" width="160" alt="08 纹理与顶点色"></a></td>
  <td>
    <strong>08 纹理与顶点色</strong> · <a href="https://learnopengl.com/Getting-started/Textures">Textures</a><br><br>
    <strong>texture2d · sample</strong>　箱子纹理乘上了顶点色。把片元输出改为只采样纹理，比较四角的颜色变化。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/08.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/09.png"><img src="CourseData/Previews/09.png" width="160" alt="09 混合两张纹理"></a></td>
  <td>
    <strong>09 混合两张纹理</strong> · <a href="https://learnopengl.com/Getting-started/Textures">Textures</a><br><br>
    <strong>setFragmentTexture · mix</strong>　把木箱和笑脸绑定到 texture(0) 与 texture(1)。mix 的第三个参数为 0.2，交换前两个参数再观察。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/09.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/10.png"><img src="CourseData/Previews/10.png" width="160" alt="10 纹理环绕"></a></td>
  <td>
    <strong>10 纹理环绕</strong> · <a href="https://learnopengl.com/Getting-started/Textures">Textures</a><br><br>
    <strong>clamp_to_edge · repeat</strong>　UV 的两个方向都跨越两个纹理周期。木箱在边缘拉伸，笑脸重复四次。比较两种采样器的寻址方式。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/10.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/11.png"><img src="CourseData/Previews/11.png" width="160" alt="11 调节混合比例"></a></td>
  <td>
    <strong>11 调节混合比例</strong> · <a href="https://learnopengl.com/Getting-started/Textures">Textures</a><br><br>
    <strong>Slider · 片元常量</strong>　拖动下方滑块，从木箱过渡到笑脸。左端为 0，右端为 1，初始值与第 09 课相同。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/11.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/12.png"><img src="CourseData/Previews/12.png" width="160" alt="12 二维旋转"></a></td>
  <td>
    <strong>12 二维旋转</strong> · <a href="https://learnopengl.com/Getting-started/Transformations">Transformations</a><br><br>
    <strong>simd_float4x4 · Z 轴旋转</strong>　木箱绕原点旋转。尝试在旋转前后分别添加平移，比较自转和绕原点公转的差别。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/12.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-13"></a>

### 入门 · 三维空间与摄像机

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/13.png"><img src="CourseData/Previews/13.png" width="160" alt="13 进入三维空间"></a></td>
  <td>
    <strong>13 进入三维空间</strong> · <a href="https://learnopengl.com/Getting-started/Coordinate-Systems">Coordinate Systems</a><br><br>
    <strong>Metal NDC · 透视除法</strong>　正方形绕 X 轴倾斜，远处的边看起来更短。沿着 projection × view × model 从右向左读变换。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/13.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/14.png"><img src="CourseData/Previews/14.png" width="160" alt="14 旋转的立方体"></a></td>
  <td>
    <strong>14 旋转的立方体</strong> · <a href="https://learnopengl.com/Getting-started/Coordinate-Systems">Coordinate Systems</a><br><br>
    <strong>depth32Float · less</strong>　十二个三角形组成六个面。深度缓冲清为 1，只有更近的片元才通过 less 测试。尝试关闭深度测试。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L68">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/14.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/15.png"><img src="CourseData/Previews/15.png" width="160" alt="15 多个立方体"></a></td>
  <td>
    <strong>15 多个立方体</strong> · <a href="https://learnopengl.com/Getting-started/Coordinate-Systems">Coordinate Systems</a><br><br>
    <strong>MTLBuffer · 模型变换</strong>　同一组顶点绘制十次。每三个箱子中有一个会转动，看看循环里哪一行改变了它的模型矩阵。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L87">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/15.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/16.png"><img src="CourseData/Previews/16.png" width="160" alt="16 环绕摄像机"></a></td>
  <td>
    <strong>16 环绕摄像机</strong> · <a href="https://learnopengl.com/Getting-started/Camera">Camera</a><br><br>
    <strong>LookAt · 环绕轨道</strong>　箱子的位置固定，摄像机沿圆周运动并始终看向原点。暂停后比较近处和远处物体的大小。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L78">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/16.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/17.png"><img src="CourseData/Previews/17.png" width="160" alt="17 手势移动摄像机"></a></td>
  <td>
    <strong>17 手势移动摄像机</strong> · <a href="https://learnopengl.com/Getting-started/Camera">Camera</a><br><br>
    <strong>视图矩阵 · 相机位移</strong>　左右拖动平移视点，上下拖动改变远近，双击复位。观察近处的箱子比远处的箱子移动得更快。<br><br>
    <a href="LearnMetal/Lessons/GettingStarted.swift#L78">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L5">textured</a> · <a href="docs/mac/17.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-18"></a>

### 光照 · 材质与贴图

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/18.png"><img src="CourseData/Previews/18.png" width="160" alt="18 物体颜色与光色"></a></td>
  <td>
    <strong>18 物体颜色与光色</strong> · <a href="https://learnopengl.com/Lighting/Colors">Colors</a><br><br>
    <strong>颜色分量相乘</strong>　物体色与光色逐通道相乘。小方块直接输出灯的颜色，可以用它区分光源变化与材质变化。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/18.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/19.png"><img src="CourseData/Previews/19.png" width="160" alt="19 基础光照"></a></td>
  <td>
    <strong>19 基础光照</strong> · <a href="https://learnopengl.com/Lighting/Basic-Lighting">Basic Lighting</a><br><br>
    <strong>Phong 光照模型</strong>　观察光源移动时三个面的明暗。依次只保留环境光、漫反射和镜面反射，比较各自的贡献。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/19.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/20.png"><img src="CourseData/Previews/20.png" width="160" alt="20 材质"></a></td>
  <td>
    <strong>20 材质</strong> · <a href="https://learnopengl.com/Lighting/Materials">Materials</a><br><br>
    <strong>环境光、漫反射与高光</strong>　光源颜色随时间变化，物体材质保持不变。增大 shininess，观察高光范围如何收缩。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/20.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/21.png"><img src="CourseData/Previews/21.png" width="160" alt="21 光照贴图"></a></td>
  <td>
    <strong>21 光照贴图</strong> · <a href="https://learnopengl.com/Lighting/Lighting-maps">Lighting maps</a><br><br>
    <strong>漫反射率与镜面反射率</strong>　木板和金属边框有不同的反光程度。对照镜面贴图的明暗区域，观察移动光源下的高光。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/21.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/22.png"><img src="CourseData/Previews/22.png" width="160" alt="22 发光文字"></a></td>
  <td>
    <strong>22 发光文字</strong> · <a href="https://learnopengl.com/Lighting/Lighting-maps">Lighting maps</a><br><br>
    <strong>自发光贴图</strong>　第三张纹理把绿色字符叠加到箱子上。暂停在暗面可见的位置，比较字符和金属边框的亮度。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/22.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-23"></a>

### 光照 · 光源与场景

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/23.png"><img src="CourseData/Previews/23.png" width="160" alt="23 平行光"></a></td>
  <td>
    <strong>23 平行光</strong> · <a href="https://learnopengl.com/Lighting/Light-casters">Light casters</a><br><br>
    <strong>方向固定的光源</strong>　拖动相机观察远近不同的箱子，双击复位。平行光只指定方向，亮度不会随光源距离衰减。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/23.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/24.png"><img src="CourseData/Previews/24.png" width="160" alt="24 点光源"></a></td>
  <td>
    <strong>24 点光源</strong> · <a href="https://learnopengl.com/Lighting/Light-casters">Light casters</a><br><br>
    <strong>距离衰减</strong>　距离越大，分母中的线性项和平方项越大。拖动相机靠近移动的小白方块，对照附近箱子的照度。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/24.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/25.png"><img src="CourseData/Previews/25.png" width="160" alt="25 手电筒"></a></td>
  <td>
    <strong>25 手电筒</strong> · <a href="https://learnopengl.com/Lighting/Light-casters">Light casters</a><br><br>
    <strong>聚光锥与平滑边缘</strong>　拖动画面移动手电筒，双击复位。中央最亮，内外锥角之间逐渐变暗。试着缩小两个角度的差值。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/25.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/26.png"><img src="CourseData/Previews/26.png" width="160" alt="26 多光源"></a></td>
  <td>
    <strong>26 多光源</strong> · <a href="https://learnopengl.com/Lighting/Multiple-lights">Multiple lights</a><br><br>
    <strong>平行光、点光与聚光</strong>　场景中有一束平行光、四盏点光源和一支手电筒。拖动相机观察哪些光跟着移动，双击复位。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/26.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/27.png"><img src="CourseData/Previews/27.png" width="160" alt="27 暖色多光源场景"></a></td>
  <td>
    <strong>27 暖色多光源场景</strong> · <a href="https://learnopengl.com/Lighting/Multiple-lights">Multiple lights</a><br><br>
    <strong>彩色点光源与环绕视角</strong>　观察暖色背景下不同颜色的灯如何影响箱子。左右拖动调整环绕角度，上下拖动调整半径，双击复位。<br><br>
    <a href="LearnMetal/Lessons/Lighting.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Lighting.metal#L36">lightScene</a> · <a href="docs/mac/27.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-28"></a>

### 模型加载

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/28.png"><img src="CourseData/Previews/28.png" width="160" alt="28 解读模型文件"></a></td>
  <td>
    <strong>28 解读模型文件</strong> · <a href="https://learnopengl.com/Model-Loading/Assimp">Assimp</a><br><br>
    <strong>OBJ · 扇形三角化</strong>　按对象读取塔身和叶片。将 OBJ 的一基索引减一，用扇形三角化拆分凸多边形，再把三角形的边送给线图元。<br><br>
    <a href="LearnMetal/Lessons/Windmill.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L12">pigment</a> · <a href="CourseData/Windmill.obj">OBJ</a> · <a href="docs/mac/28.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/29.png"><img src="CourseData/Previews/29.png" width="160" alt="29 网格与索引"></a></td>
  <td>
    <strong>29 网格与索引</strong> · <a href="https://learnopengl.com/Model-Loading/Mesh">Mesh</a><br><br>
    <strong>MTLBuffer · 索引网格</strong>　颜色表示法线方向。一个位置在相邻的硬边面上对应不同的法线，比较面内共享和面间拆分的顶点。<br><br>
    <a href="LearnMetal/Lessons/Windmill.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L16">solid</a> · <a href="CourseData/Windmill.obj">OBJ</a> · <a href="docs/mac/29.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/30.png"><img src="CourseData/Previews/30.png" width="160" alt="30 组合模型"></a></td>
  <td>
    <strong>30 组合模型</strong> · <a href="https://learnopengl.com/Model-Loading/Model">Model</a><br><br>
    <strong>子网格 · 材质 · 局部变换</strong>　塔身与叶片共享模型空间。叶片以轮轴为中心旋转，各部分的颜色来自 MTL 文件。<br><br>
    <a href="LearnMetal/Lessons/Windmill.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L16">solid</a> · <a href="CourseData/Windmill.obj">OBJ</a> · <a href="docs/mac/30.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-31"></a>

### 高级 OpenGL · 测试与混合

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/31.png"><img src="CourseData/Previews/31.png" width="160" alt="31 深度测试"></a></td>
  <td>
    <strong>31 深度测试</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Depth-testing">Depth testing</a><br><br>
    <strong>MTLDepthStencilState · less</strong>　两边都先画近处的珊瑚色箱，再画远处的蓝箱。用裁剪矩形限制两次绘制范围，只在右半开启深度写入与比较。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L24">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L16">solid</a> · <a href="docs/mac/31.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/32.png"><img src="CourseData/Previews/32.png" width="160" alt="32 模板描边"></a></td>
  <td>
    <strong>32 模板描边</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Stencil-testing">Stencil testing</a><br><br>
    <strong>模板写入 · notEqual</strong>　先把物体覆盖的像素写成 1，再放大模型，仅在模板不为 1 的区域绘制金色轮廓。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L32">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L16">solid</a> · <a href="docs/mac/32.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/33.png"><img src="CourseData/Previews/33.png" width="160" alt="33 半透明叠加"></a></td>
  <td>
    <strong>33 半透明叠加</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Blending">Blending</a><br><br>
    <strong>Alpha 混合 · 深度只读</strong>　三层半透明玻璃在深度方向交错。先画不透明物体，关闭深度写入，再按相机距离从远到近混合。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L39">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L16">solid</a> · <a href="docs/mac/33.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/34.png"><img src="CourseData/Previews/34.png" width="160" alt="34 正面和背面"></a></td>
  <td>
    <strong>34 正面和背面</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Face-culling">Face culling</a><br><br>
    <strong>setFrontFacing · setCullMode</strong>　同一立方体分左右两次绘制。左半剔除背面，右半剔除正面，观察箱子内壁和外壁的区别。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L60">Swift</a> · <a href="LearnMetal/Shaders/Common.metal#L16">solid</a> · <a href="docs/mac/34.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/35.png"><img src="CourseData/Previews/35.png" width="160" alt="35 帧缓冲与卷积"></a></td>
  <td>
    <strong>35 帧缓冲与卷积</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Framebuffers">Framebuffers</a><br><br>
    <strong>Render Target · Sobel</strong>　先将场景渲染到纹理，再取邻域样本。左半保留原图，右半显示亮度梯度得到的轮廓。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L24">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L3">sobel</a> · <a href="docs/mac/35.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/36.png"><img src="CourseData/Previews/36.png" width="160" alt="36 天空盒与反射"></a></td>
  <td>
    <strong>36 天空盒与反射</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Cubemaps">Cubemaps</a><br><br>
    <strong>texturecube · reflect</strong>　六个方向组成一张环境贴图。比较背景射线与球面反射方向在同一张立方体贴图中的采样结果。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L125">sky</a> · <a href="LearnMetal/Shaders/Environment.metal">生成贴图</a> · <a href="docs/mac/36.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-37"></a>

### 高级 OpenGL · 数据与绘制

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/37.png"><img src="CourseData/Previews/37.png" width="160" alt="37 分段更新缓冲"></a></td>
  <td>
    <strong>37 分段更新缓冲</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Advanced-Data">Advanced Data</a><br><br>
    <strong>MTLBuffer.contents · 字节偏移</strong>　同一块缓冲前半存位置、后半存颜色。每帧只改位置段，用同一缓冲的两个偏移分别绑定顶点参数。<br><br>
    <a href="LearnMetal/Lessons/Submission.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L19">waveform</a> · <a href="docs/mac/37.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/38.png"><img src="CourseData/Previews/38.png" width="160" alt="38 共享变换"></a></td>
  <td>
    <strong>38 共享变换</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Advanced-GLSL">Advanced GLSL</a><br><br>
    <strong>常量缓冲 · 切换管线</strong>　两条渲染管线引用同一块矩阵缓冲。每帧更新一次，两组图形一起转动。<br><br>
    <a href="LearnMetal/Lessons/Submission.swift#L52">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L26">sharedTransform</a> · <a href="docs/mac/38.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/39.png"><img src="CourseData/Previews/39.png" width="160" alt="39 从点扩展图元"></a></td>
  <td>
    <strong>39 从点扩展图元</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Geometry-Shader">Geometry Shader</a><br><br>
    <strong>vertex_id · 锚点展开</strong>　每个锚点用九个顶点生成墙面与屋顶。在顶点函数里用 vertex_id 定位锚点和局部顶点。<br><br>
    <a href="LearnMetal/Lessons/Submission.swift#L65">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L38">houses</a> · <a href="docs/mac/39.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/40.png"><img src="CourseData/Previews/40.png" width="160" alt="40 实例化绘制"></a></td>
  <td>
    <strong>40 实例化绘制</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Instancing">Instancing</a><br><br>
    <strong>instance_id · 实例绘制</strong>　一次绘制 81 个风车。顶点函数用 instance_id 查中心、半径和相位，所有实例复用同一组叶片顶点。<br><br>
    <a href="LearnMetal/Lessons/Submission.swift#L74">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L46">pinwheels</a> · <a href="docs/mac/40.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/41.png"><img src="CourseData/Previews/41.png" width="160" alt="41 多重采样抗锯齿"></a></td>
  <td>
    <strong>41 多重采样抗锯齿</strong> · <a href="https://learnopengl.com/Advanced-OpenGL/Anti-Aliasing">Anti Aliasing</a><br><br>
    <strong>4× MSAA · multisampleResolve</strong>　左侧每像素采样一次，右侧在四个样本上测试覆盖率，再解析到单采样纹理。放大观察斜线。<br><br>
    <a href="LearnMetal/Lessons/Submission.swift#L95">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L59">compareSamples</a> · <a href="docs/mac/41.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-42"></a>

### 高级光照 · 阴影与表面

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/42.png"><img src="CourseData/Previews/42.png" width="160" alt="42 两种高光模型"></a></td>
  <td>
    <strong>42 两种高光模型</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Advanced-Lighting">Advanced Lighting</a><br><br>
    <strong>Phong · Blinn–Phong</strong>　同一组光照参数下，左球用反射向量，右球用半程向量。观察高光范围和移动轨迹。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L4">gloss</a> · <a href="docs/mac/42.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/43.png"><img src="CourseData/Previews/43.png" width="160" alt="43 在线性空间计算光照"></a></td>
  <td>
    <strong>43 在线性空间计算光照</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Gamma-Correction">Gamma Correction</a><br><br>
    <strong>sRGB · Gamma</strong>　上排直接在编码值上乘亮度，下排先解码、在线性空间计算再编码。比较暗部的层次。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L30">gammaBands</a> · <a href="docs/mac/43.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/44.png"><img src="CourseData/Previews/44.png" width="160" alt="44 平行光阴影"></a></td>
  <td>
    <strong>44 平行光阴影</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping">Shadow Mapping</a><br><br>
    <strong>depth2d · 正交投影</strong>　先从光源视角记录最近深度，再从相机视角比较。调整偏移量，观察自阴影和阴影悬浮的取舍。<br><br>
    <a href="LearnMetal/Lessons/Shadows.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Shadows.metal#L34">directionalShadow</a> · <a href="docs/mac/44.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/45.png"><img src="CourseData/Previews/45.png" width="160" alt="45 点光源阴影"></a></td>
  <td>
    <strong>45 点光源阴影</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Shadows/Point-Shadows">Point Shadows</a><br><br>
    <strong>texturecube · 径向深度</strong>　以灯为原点，向六个方向绘制径向深度。按灯到片元的方向采样深度立方体，比较距离，判断是否被挡住。<br><br>
    <a href="LearnMetal/Lessons/Shadows.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Shadows.metal#L11">pointShadow</a> · <a href="docs/mac/45.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/46.png"><img src="CourseData/Previews/46.png" width="160" alt="46 法线贴图"></a></td>
  <td>
    <strong>46 法线贴图</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Normal-Mapping">Normal Mapping</a><br><br>
    <strong>计算着色器 · TBN</strong>　左侧使用几何法线，右侧采样砖墙法线贴图。观察光源经过砖缝时的明暗变化。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L54">brickWall</a> · <a href="LearnMetal/Shaders/Environment.metal">生成贴图</a> · <a href="docs/mac/46.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/47.png"><img src="CourseData/Previews/47.png" width="160" alt="47 视差遮蔽映射"></a></td>
  <td>
    <strong>47 视差遮蔽映射</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Parallax-Mapping">Parallax Mapping</a><br><br>
    <strong>切线空间 · 遮蔽步进</strong>　左侧只改变法线，右侧沿切线空间视线穿过多层高度，观察砖缝相对表面的位移。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L54">brickWall</a> · <a href="LearnMetal/Shaders/Environment.metal">生成贴图</a> · <a href="docs/mac/47.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-48"></a>

### 高级光照 · 多遍渲染

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/48.png"><img src="CourseData/Previews/48.png" width="160" alt="48 高动态范围"></a></td>
  <td>
    <strong>48 高动态范围</strong> · <a href="https://learnopengl.com/Advanced-Lighting/HDR">HDR</a><br><br>
    <strong>rgba16Float · 曝光</strong>　同一张高亮场景，左半直接截断，右半按曝光做色调映射，观察灯芯附近的颜色。<br><br>
    <a href="LearnMetal/Lessons/Multipass.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Deferred.metal#L22">toneMap</a> · <a href="docs/mac/48.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/49.png"><img src="CourseData/Previews/49.png" width="160" alt="49 泛光"></a></td>
  <td>
    <strong>49 泛光</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Bloom">Bloom</a><br><br>
    <strong>亮部提取 · 高斯滤波</strong>　从 HDR 颜色中提取亮部，先横向、再纵向模糊，最后和原图相加。左半保留无泛光结果。<br><br>
    <a href="LearnMetal/Lessons/Multipass.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Deferred.metal#L44">filterBright</a> · <a href="docs/mac/49.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/50.png"><img src="CourseData/Previews/50.png" width="160" alt="50 延迟着色"></a></td>
  <td>
    <strong>50 延迟着色</strong> · <a href="https://learnopengl.com/Advanced-Lighting/Deferred-Shading">Deferred Shading</a><br><br>
    <strong>多颜色附件 · G-buffer</strong>　一次几何绘制写入颜色、观察空间法线和位置三个附件。左列依次显示它们，右侧在屏幕空间计算 14 盏点光源。<br><br>
    <a href="LearnMetal/Lessons/Multipass.swift#L32">Swift</a> · <a href="LearnMetal/Shaders/Deferred.metal#L71">deferredLight</a> · <a href="docs/mac/50.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/51.png"><img src="CourseData/Previews/51.png" width="160" alt="51 屏幕空间环境光遮蔽"></a></td>
  <td>
    <strong>51 屏幕空间环境光遮蔽</strong> · <a href="https://learnopengl.com/Advanced-Lighting/SSAO">SSAO</a><br><br>
    <strong>观察空间 · 半球采样</strong>　在观察空间沿法线半球采样并重新投影。左边显示遮蔽因子，右边把遮蔽应用到环境光，留意接触面。<br><br>
    <a href="LearnMetal/Lessons/Multipass.swift#L32">Swift</a> · <a href="LearnMetal/Shaders/Deferred.metal#L102">occlusion</a> · <a href="docs/mac/51.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-52"></a>

### PBR · 材质与环境光

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/52.png"><img src="CourseData/Previews/52.png" width="160" alt="52 金属度与粗糙度"></a></td>
  <td>
    <strong>52 金属度与粗糙度</strong> · <a href="https://learnopengl.com/PBR/Theory">Theory</a><br><br>
    <strong>能量守恒 · Fresnel</strong>　每一列向右增加粗糙度，每一行向上增加金属度。比较介电材质的漫反射与金属的有色反射。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L97">microfacet</a> · <a href="docs/mac/52.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/53.png"><img src="CourseData/Previews/53.png" width="160" alt="53 微表面直接光照"></a></td>
  <td>
    <strong>53 微表面直接光照</strong> · <a href="https://learnopengl.com/PBR/Lighting">Lighting</a><br><br>
    <strong>Cook–Torrance · GGX</strong>　左右两盏灯照亮不同材质的球体。比较法线分布、几何遮蔽和菲涅耳项如何共同塑造高光。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L97">microfacet</a> · <a href="docs/mac/53.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/54.png"><img src="CourseData/Previews/54.png" width="160" alt="54 漫反射环境光"></a></td>
  <td>
    <strong>54 漫反射环境光</strong> · <a href="https://learnopengl.com/PBR/IBL/Diffuse-irradiance">Diffuse irradiance</a><br><br>
    <strong>纹理立方体 · 余弦加权积分</strong>　计算内核在法线半球上对 HDR 环境做余弦加权采样。预先积分后，片元函数只需按法线查询辐照度。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L144">illustrateIBL</a> · <a href="LearnMetal/Shaders/Environment.metal">生成贴图</a> · <a href="docs/mac/54.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/55.png"><img src="CourseData/Previews/55.png" width="160" alt="55 镜面环境光"></a></td>
  <td>
    <strong>55 镜面环境光</strong> · <a href="https://learnopengl.com/PBR/IBL/Specular-IBL">Specular IBL</a><br><br>
    <strong>GGX 预过滤 · BRDF LUT</strong>　把不同粗糙度的预过滤结果写进六级 mip。反射方向决定采样位置，粗糙度决定层级，再按视角和粗糙度查 BRDF 积分表。<br><br>
    <a href="LearnMetal/Lessons/Surface.swift#L14">Swift</a> · <a href="LearnMetal/Shaders/Surface.metal#L144">illustrateIBL</a> · <a href="LearnMetal/Shaders/Environment.metal">生成贴图</a> · <a href="docs/mac/55.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-56"></a>

### 实战 · 调试与文字

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/56.png"><img src="CourseData/Previews/56.png" width="160" alt="56 定位绘制错误"></a></td>
  <td>
    <strong>56 定位绘制错误</strong> · <a href="https://learnopengl.com/In-Practice/Debugging">Debugging</a><br><br>
    <strong>MTLLibrary · 函数查找</strong>　先查找存在的函数，再故意查找缺失的函数，捕获错误。下方立方体验证正确管线仍能工作。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L13">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L133">glyph</a> · <a href="docs/mac/56.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/57.png"><img src="CourseData/Previews/57.png" width="160" alt="57 文字渲染"></a></td>
  <td>
    <strong>57 文字渲染</strong> · <a href="https://learnopengl.com/In-Practice/Text-Rendering">Text Rendering</a><br><br>
    <strong>Core Text · R8 字形图集</strong>　Core Text 生成单通道图集，Metal 用覆盖率作为 Alpha。大小不同的文字共享字形，按基线和推进量排版。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L31">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L133">glyph</a> · <a href="LearnMetal/Lessons/Atlas.swift">图集</a> · <a href="docs/mac/57.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-58"></a>

### 实战 · 星港巡航

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/58.png"><img src="CourseData/Previews/58.png" width="160" alt="58 星港巡航"></a></td>
  <td>
    <strong>58 星港巡航</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Breakout">Breakout</a><br><br>
    <strong>目标与操作</strong>　左右拖动飞船接住能量球，点亮所有信标。碰到边界时球会反弹，漏接会失去一格能量。结束后轻触重开。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L48">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L82">游戏逻辑</a> · <a href="docs/mac/58.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/59.png"><img src="CourseData/Previews/59.png" width="160" alt="59 搭建固定步长循环"></a></td>
  <td>
    <strong>59 搭建固定步长循环</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Setting-up">Setting up</a><br><br>
    <strong>固定步长 · 120 Hz</strong>　拖动飞船。绘制时钟与逻辑时钟分开，模拟以每秒 120 步更新。背景星点展示世界坐标到屏幕的映射。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L79">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L95">游戏逻辑</a> · <a href="docs/mac/59.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/60.png"><img src="CourseData/Previews/60.png" width="160" alt="60 绘制精灵"></a></td>
  <td>
    <strong>60 绘制精灵</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Rendering-Sprites">Rendering Sprites</a><br><br>
    <strong>纹理图集 · 批量绘制</strong>　飞船、信标和能量球取自同一张程序生成的图集，使用不同 UV 区域。观察它们的尺寸、朝向和透明边缘。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L83">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L5">游戏逻辑</a> · <a href="LearnMetal/Lessons/Atlas.swift">图集</a> · <a href="docs/mac/60.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/61.png"><img src="CourseData/Previews/61.png" width="160" alt="61 读取关卡"></a></td>
  <td>
    <strong>61 读取关卡</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Levels">Levels</a><br><br>
    <strong>数据驱动 · 坐标变换</strong>　轻触切换弧线与双翼星阵。两种布局从同一份关卡文件载入，用归一化坐标定位信标。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L96">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L74">游戏逻辑</a> · <a href="docs/mac/61.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/62.png"><img src="CourseData/Previews/62.png" width="160" alt="62 能量球运动"></a></td>
  <td>
    <strong>62 能量球运动</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Collisions/Ball">Ball</a><br><br>
    <strong>速度积分 · 边界反弹</strong>　左右拖动飞船，观察球沿速度方向运动。在边界只反转法向分量，切向速度保持不变。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L71">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L140">游戏逻辑</a> · <a href="docs/mac/62.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/63.png"><img src="CourseData/Previews/63.png" width="160" alt="63 检测碰撞"></a></td>
  <td>
    <strong>63 检测碰撞</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-detection">Collision detection</a><br><br>
    <strong>圆与矩形 · 最近点</strong>　能量球与信标重叠时信标变亮。本课保留穿透，便于看清碰撞检测与响应的分工。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L71">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L118">游戏逻辑</a> · <a href="docs/mac/63.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/64.png"><img src="CourseData/Previews/64.png" width="160" alt="64 碰撞响应"></a></td>
  <td>
    <strong>64 碰撞响应</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-resolution">Collision resolution</a><br><br>
    <strong>位置修正 · 反射</strong>　将球推出重叠区域，仅反射指向接触面的速度分量。用飞船边缘接球，观察出射角。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L71">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L126">游戏逻辑</a> · <a href="docs/mac/64.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/65.png"><img src="CourseData/Previews/65.png" width="160" alt="65 粒子尾迹"></a></td>
  <td>
    <strong>65 粒子尾迹</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Particles">Particles</a><br><br>
    <strong>短寿命粒子 · 透明度</strong>　沿运动轨迹发射粒子。每颗粒子有自己的出生时间和漂移速度，透明度随剩余寿命递减。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L97">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L181">游戏逻辑</a> · <a href="docs/mac/65.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/66.png"><img src="CourseData/Previews/66.png" width="160" alt="66 离屏后处理"></a></td>
  <td>
    <strong>66 离屏后处理</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Postprocessing">Postprocessing</a><br><br>
    <strong>离屏纹理 · 全屏三角形</strong>　先把星港绘制到离屏纹理，再通过全屏片元着色器添加扫描线与暗角。观察边缘和中央的亮度。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L47">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L63">scanlines</a> · <a href="LearnMetal/Lessons/Harbor.swift#L5">游戏逻辑</a> · <a href="docs/mac/66.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/67.png"><img src="CourseData/Previews/67.png" width="160" alt="67 收集增益"></a></td>
  <td>
    <strong>67 收集增益</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Powerups">Powerups</a><br><br>
    <strong>掉落物 · 倒计时</strong>　用飞船接住下落的绿色芯片。增益会暂时扩宽接球范围，倒计时结束后恢复。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L102">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L169">游戏逻辑</a> · <a href="docs/mac/67.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/68.png"><img src="CourseData/Previews/68.png" width="160" alt="68 碰撞音效"></a></td>
  <td>
    <strong>68 碰撞音效</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Audio">Audio</a><br><br>
    <strong>AVAudioPlayer · 事件触发</strong>　轻触打开音效，左右拖动接球。碰撞和收集使用不同的短音效，再次轻触关闭。默认静音。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L49">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L48">游戏逻辑</a> · <a href="docs/mac/68.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/69.png"><img src="CourseData/Previews/69.png" width="160" alt="69 绘制计分板"></a></td>
  <td>
    <strong>69 绘制计分板</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Render-text">Render text</a><br><br>
    <strong>字形批次 · 游戏状态</strong>　左上角显示已点亮的信标，右上显示剩余能量。文字最后绘制，不受场景后处理影响。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L50">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L133">glyph</a> · <a href="LearnMetal/Lessons/Harbor.swift#L5">游戏逻辑</a> · <a href="LearnMetal/Lessons/Atlas.swift">图集</a> · <a href="docs/mac/69.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/70.png"><img src="CourseData/Previews/70.png" width="160" alt="70 星港巡航 · 完整挑战"></a></td>
  <td>
    <strong>70 星港巡航 · 完整挑战</strong> · <a href="https://learnopengl.com/In-Practice/2D-Game/Final-thoughts">Final thoughts</a><br><br>
    <strong>两关 · 胜负与重开</strong>　拖动飞船控制反弹角，接住增益并点亮两关的全部信标。轻触切换音效，胜利或能量耗尽后轻触重新开始。<br><br>
    <a href="LearnMetal/Lessons/Practice.swift#L56">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L129">sprite</a> · <a href="LearnMetal/Lessons/Harbor.swift#L133">游戏逻辑</a> · <a href="docs/mac/70.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-71"></a>

### 专题 · 透明与骨骼

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/71.png"><img src="CourseData/Previews/71.png" width="160" alt="71 透明物体的顺序依赖"></a></td>
  <td>
    <strong>71 透明物体的顺序依赖</strong> · <a href="https://learnopengl.com/Guest-Articles/2020/OIT/Introduction">OIT · Introduction</a><br><br>
    <strong>源 Alpha · 绘制顺序</strong>　三张半透明面片在左右两边以相反顺序叠加。观察交叠区域的颜色，再与下一课比较。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L95">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L82">over</a> · <a href="docs/mac/71.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/72.png"><img src="CourseData/Previews/72.png" width="160" alt="72 加权混合透明"></a></td>
  <td>
    <strong>72 加权混合透明</strong> · <a href="https://learnopengl.com/Guest-Articles/2020/OIT/Weighted-Blended">OIT · Weighted Blended</a><br><br>
    <strong>独立附件混合 · Weighted OIT</strong>　用两个颜色附件同时累积加权颜色与透射率。左右采用相反提交顺序，交叠处应保持一致。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L95">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L91">accumulate</a> · <a href="docs/mac/72.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/73.png"><img src="CourseData/Previews/73.png" width="160" alt="73 骨骼蒙皮"></a></td>
  <td>
    <strong>73 骨骼蒙皮</strong> · <a href="https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation">Skeletal Animation</a><br><br>
    <strong>线性混合蒙皮 · 关节矩阵</strong>　两节骨骼带动一条柔性尾鳍。观察关节附近的顶点如何按权重混合两套骨骼矩阵。<br><br>
    <a href="LearnMetal/Lessons/Pipeline.swift#L73">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L106">skin</a> · <a href="docs/mac/73.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-74"></a>

### 专题 · 场景与曲面

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/74.png"><img src="CourseData/Previews/74.png" width="160" alt="74 级联阴影"></a></td>
  <td>
    <strong>74 级联阴影</strong> · <a href="https://learnopengl.com/Guest-Articles/2021/CSM">Cascaded Shadow Maps</a><br><br>
    <strong>两级深度图 · 视距分区</strong>　近处和远处使用不同覆盖范围的光源矩阵与深度纹理。用冷暖色标出相机深度分区。<br><br>
    <a href="LearnMetal/Lessons/Shadows.swift#L5">Swift</a> · <a href="LearnMetal/Shaders/Shadows.metal#L34">directionalShadow</a> · <a href="docs/mac/74.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/75.png"><img src="CourseData/Previews/75.png" width="160" alt="75 场景图"></a></td>
  <td>
    <strong>75 场景图</strong> · <a href="https://learnopengl.com/Guest-Articles/2021/Scene/Scene-Graph">Scene Graph</a><br><br>
    <strong>父子变换 · 递归遍历</strong>　行星绕恒星运动，卫星继承行星的平移。自转和公转使用独立节点，避免缩放传递到子轨道。<br><br>
    <a href="LearnMetal/Lessons/Scenes.swift#L54">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L101">planet</a> · <a href="docs/mac/75.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/76.png"><img src="CourseData/Previews/76.png" width="160" alt="76 视锥剔除"></a></td>
  <td>
    <strong>76 视锥剔除</strong> · <a href="https://learnopengl.com/Guest-Articles/2021/Scene/Frustum-Culling">Frustum Culling</a><br><br>
    <strong>裁剪矩阵 · 包围球</strong>　从裁剪矩阵提取六个平面，近平面取 z 行。左边画出所有候选物体和视锥，右边只提交包围球与视锥相交的物体。<br><br>
    <a href="LearnMetal/Lessons/Scenes.swift#L82">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L50">frustum</a> · <a href="docs/mac/76.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/77.png"><img src="CourseData/Previews/77.png" width="160" alt="77 高度场地形"></a></td>
  <td>
    <strong>77 高度场地形</strong> · <a href="https://learnopengl.com/Guest-Articles/2021/Tessellation/Height-map">Height map</a><br><br>
    <strong>高度采样 · 网格索引</strong>　对规则网格的顶点采样高度场，用相邻样本估算法线。观察山脊和海岸线的起伏。<br><br>
    <a href="LearnMetal/Lessons/Terrain.swift#L4">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L91">terrain</a> · <a href="docs/mac/77.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/78.png"><img src="CourseData/Previews/78.png" width="160" alt="78 自适应曲面细分"></a></td>
  <td>
    <strong>78 自适应曲面细分</strong> · <a href="https://learnopengl.com/Guest-Articles/2021/Tessellation/Tessellation">Tessellation</a><br><br>
    <strong>自适应网格 · 三角形边线</strong>　在 CPU 按高度变化细分三角形，再用 Metal 叠加线框。比较平地与山脊的网格密度。<br><br>
    <a href="LearnMetal/Lessons/Terrain.swift#L34">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L91">terrain</a> · <a href="docs/mac/78.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/79.png"><img src="CourseData/Previews/79.png" width="160" alt="79 隔离绑定状态"></a></td>
  <td>
    <strong>79 隔离绑定状态</strong> · <a href="https://learnopengl.com/Guest-Articles/2021/DSA">Direct State Access</a><br><br>
    <strong>独立 MTLBuffer · 显式绑定</strong>　分别更新两个缓冲并显式绑定到顶点槽位。改变第二条曲线的频率，观察第一条是否受影响。<br><br>
    <a href="LearnMetal/Lessons/Submission.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Pipeline.metal#L19">waveform</a> · <a href="docs/mac/79.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

<a id="lesson-80"></a>

### 专题 · 并行计算与光照

<table>
<tr>
  <td width="180"><a href="CourseData/Previews/80.png"><img src="CourseData/Previews/80.png" width="160" alt="80 并行更新二维网格"></a></td>
  <td>
    <strong>80 并行更新二维网格</strong> · <a href="https://learnopengl.com/Guest-Articles/2022/Compute-Shaders/Introduction">Compute Shaders · Introduction</a><br><br>
    <strong>MTLComputeCommandEncoder · 双缓冲</strong>　160 × 160 个线程分别更新一个格点。R、G 通道保存本步与上一步高度，读邻居后把新结果写到另一张纹理。<br><br>
    <a href="LearnMetal/Lessons/Scenes.swift#L118">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L111">advanceGrid</a> · <a href="docs/mac/80.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/81.png"><img src="CourseData/Previews/81.png" width="160" alt="81 多尺度泛光"></a></td>
  <td>
    <strong>81 多尺度泛光</strong> · <a href="https://learnopengl.com/Guest-Articles/2022/Phys.-Based-Bloom">Phys. Based Bloom</a><br><br>
    <strong>纹理金字塔 · 多尺度重建</strong>　从 HDR 场景建立五层降采样纹理，再用 3 × 3 帐篷核逐层放大并相加。与 49 课对照光晕的宽度。<br><br>
    <a href="LearnMetal/Lessons/Multipass.swift#L6">Swift</a> · <a href="LearnMetal/Shaders/Deferred.metal#L143">upsample</a> · <a href="docs/mac/81.png">Mac 渲染图</a>
  </td>
</tr>
<tr>
  <td width="180"><a href="CourseData/Previews/82.png"><img src="CourseData/Previews/82.png" width="160" alt="82 矩形面光源"></a></td>
  <td>
    <strong>82 矩形面光源</strong> · <a href="https://learnopengl.com/Guest-Articles/2022/Area-Lights">Area Lights</a><br><br>
    <strong>分层采样 · 软阴影</strong>　在矩形灯上分层取 8 × 8 个样本，分别计算距离、朝向和遮挡。灯移动时，观察地面半影的宽度。<br><br>
    <a href="LearnMetal/Core/Frame.swift#L131">Swift</a> · <a href="LearnMetal/Shaders/Topics.metal#L13">areaLight</a> · <a href="docs/mac/82.png">Mac 渲染图</a>
  </td>
</tr>
</table>

[返回章节目录](#learnmetal)

## 验证全部示例

在 Mac 的终端进入仓库，选择要验证的目标。真机使用本机已有的签名和描述文件。
脚本只会安装或启动 LearnMetal。用 `xcrun devicectl list devices` 核对真机型号，
用 `xcrun simctl list devices available` 查模拟器。

```bash
./scripts/verify.sh --mac

DEVICE_ID="<真机 UDID>" DEVELOPMENT_TEAM="<本地开发团队>" \
  ./scripts/verify.sh --device

SIMULATOR_ID="<模拟器 UDID>" ./scripts/verify.sh --simulator
```

[验证入口](LearnMetal/Validation/Verify.swift) 逐课创建渲染器，直接从
`MTKView.currentDrawable` 拷贝提交前的颜色数据。等 GPU 完成后读回并保存 PNG。
[行为检查](LearnMetal/Validation/Checks.swift) 会比较两个时刻的画面，并对滑块、相机、深度、模板、透明顺序、游戏状态等做单独断言。

每次验证在 `build/verify.*/` 保存构建与运行日志、`frames/01.png` 到 `82.png`、
`report.json` 和 `difference.json`。[像素比较](scripts/Compare.swift) 用系统 ImageIO 解码。
任一 RGB 通道相差超过 20 就算差异像素，单课占比达到 1.5% 则失败。修改练习后可先查看实际输出，脚本不会改写预览和基准图。

[三次完整运行记录](docs/Verification.md) 包含原生 Mac、iPhone 真机和 iPad 模拟器的结果。

## 参考与许可

[LearnOpenGL 原站](https://learnopengl.com/) · [中文译本](https://learnopengl-cn.github.io/) · [原项目](https://github.com/zhangsirong/LearnOpenGLES)

原仓库的 [MIT 声明](LICENSE) 已保留。教程与纹理涉及 Joey de Vries 的作品，详见[素材来源与各自许可](NOTICE.md)。
