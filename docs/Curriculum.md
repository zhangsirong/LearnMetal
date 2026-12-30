# LearnMetal 课程对照表

课号和分组沿用 [LearnOpenGLES 的课程目录](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m)。每课可以对照原教程和 OpenGL ES 版的 iPhone 渲染图。这里的参考图来自原仓库。Metal 版可查看 [iPhone 真机图与逐课讲解](../README.md#逐课看图)、[Mac 渲染图](mac)和[实测报告](Verification.md)。

## 入门

### 图元与着色器

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 01 | 第一个窗口 | [Hello Window](https://learnopengl.com/Getting-started/Hello-Window) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L76) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/01.png) |
| 02 | 第一个三角形 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L78) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/02.png) |
| 03 | 用六个顶点画矩形 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L80) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/03.png) |
| 04 | 用索引画矩形 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L82) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/04.png) |
| 05 | 两种三角形 | [Hello Triangle](https://learnopengl.com/Getting-started/Hello-Triangle) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L84) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/05.png) |
| 06 | 随时间变色 | [Shaders](https://learnopengl.com/Getting-started/Shaders) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L86) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/06.png) |
| 07 | 三色渐变 | [Shaders](https://learnopengl.com/Getting-started/Shaders) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L88) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/07.png) |

### 纹理与变换

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 08 | 纹理与顶点色 | [Textures](https://learnopengl.com/Getting-started/Textures) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L92) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/08.png) |
| 09 | 混合两张纹理 | [Textures](https://learnopengl.com/Getting-started/Textures) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L94) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/09.png) |
| 10 | 纹理环绕 | [Textures](https://learnopengl.com/Getting-started/Textures) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L96) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/10.png) |
| 11 | 调节混合比例 | [Textures](https://learnopengl.com/Getting-started/Textures) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L98) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/11.png) |
| 12 | 二维旋转 | [Transformations](https://learnopengl.com/Getting-started/Transformations) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L100) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/12.png) |

### 三维空间与摄像机

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 13 | 进入三维空间 | [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L104) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/13.png) |
| 14 | 旋转的立方体 | [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L106) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/14.png) |
| 15 | 多个立方体 | [Coordinate Systems](https://learnopengl.com/Getting-started/Coordinate-Systems) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L108) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/15.png) |
| 16 | 环绕摄像机 | [Camera](https://learnopengl.com/Getting-started/Camera) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L110) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/16.png) |
| 17 | 手势移动摄像机 | [Camera](https://learnopengl.com/Getting-started/Camera) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L112) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/17.png) |

## 光照

### 材质与贴图

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 18 | 物体颜色与光色 | [Colors](https://learnopengl.com/Lighting/Colors) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L116) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/18.png) |
| 19 | 基础光照 | [Basic Lighting](https://learnopengl.com/Lighting/Basic-Lighting) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L118) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/19.png) |
| 20 | 材质 | [Materials](https://learnopengl.com/Lighting/Materials) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L120) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/20.png) |
| 21 | 光照贴图 | [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L122) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/21.png) |
| 22 | 发光文字 | [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L124) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/22.png) |

### 光源与场景

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 23 | 平行光 | [Light casters](https://learnopengl.com/Lighting/Light-casters) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L128) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/23.png) |
| 24 | 点光源 | [Light casters](https://learnopengl.com/Lighting/Light-casters) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L130) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/24.png) |
| 25 | 手电筒 | [Light casters](https://learnopengl.com/Lighting/Light-casters) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L132) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/25.png) |
| 26 | 多光源 | [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L134) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/26.png) |
| 27 | 暖色多光源场景 | [Multiple lights](https://learnopengl.com/Lighting/Multiple-lights) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L136) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/27.png) |

## 模型加载

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 28 | 解读模型文件 | [Assimp](https://learnopengl.com/Model-Loading/Assimp) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L140) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/28.png) |
| 29 | 网格与索引 | [Mesh](https://learnopengl.com/Model-Loading/Mesh) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L142) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/29.png) |
| 30 | 组合模型 | [Model](https://learnopengl.com/Model-Loading/Model) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L144) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/30.png) |

## 高级 OpenGL

### 测试与混合

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 31 | 深度测试 | [Depth testing](https://learnopengl.com/Advanced-OpenGL/Depth-testing) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L148) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/31.png) |
| 32 | 模板描边 | [Stencil testing](https://learnopengl.com/Advanced-OpenGL/Stencil-testing) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L150) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/32.png) |
| 33 | 半透明叠加 | [Blending](https://learnopengl.com/Advanced-OpenGL/Blending) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L152) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/33.png) |
| 34 | 正面和背面 | [Face culling](https://learnopengl.com/Advanced-OpenGL/Face-culling) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L154) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/34.png) |
| 35 | 帧缓冲与卷积 | [Framebuffers](https://learnopengl.com/Advanced-OpenGL/Framebuffers) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L156) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/35.png) |
| 36 | 天空盒与反射 | [Cubemaps](https://learnopengl.com/Advanced-OpenGL/Cubemaps) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L158) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/36.png) |

### 数据与绘制

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 37 | 分段更新缓冲 | [Advanced Data](https://learnopengl.com/Advanced-OpenGL/Advanced-Data) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L162) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/37.png) |
| 38 | 共享变换 | [Advanced GLSL](https://learnopengl.com/Advanced-OpenGL/Advanced-GLSL) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L164) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/38.png) |
| 39 | 从点扩展图元 | [Geometry Shader](https://learnopengl.com/Advanced-OpenGL/Geometry-Shader) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L166) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/39.png) |
| 40 | 实例化绘制 | [Instancing](https://learnopengl.com/Advanced-OpenGL/Instancing) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L168) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/40.png) |
| 41 | 多重采样抗锯齿 | [Anti Aliasing](https://learnopengl.com/Advanced-OpenGL/Anti-Aliasing) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L170) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/41.png) |

## 高级光照

### 阴影与表面

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 42 | 两种高光模型 | [Advanced Lighting](https://learnopengl.com/Advanced-Lighting/Advanced-Lighting) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L174) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/42.png) |
| 43 | 在线性空间计算光照 | [Gamma Correction](https://learnopengl.com/Advanced-Lighting/Gamma-Correction) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L176) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/43.png) |
| 44 | 平行光阴影 | [Shadow Mapping](https://learnopengl.com/Advanced-Lighting/Shadows/Shadow-Mapping) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L178) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/44.png) |
| 45 | 点光源阴影 | [Point Shadows](https://learnopengl.com/Advanced-Lighting/Shadows/Point-Shadows) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L180) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/45.png) |
| 46 | 法线贴图 | [Normal Mapping](https://learnopengl.com/Advanced-Lighting/Normal-Mapping) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L182) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/46.png) |
| 47 | 视差遮蔽映射 | [Parallax Mapping](https://learnopengl.com/Advanced-Lighting/Parallax-Mapping) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L184) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/47.png) |

### 多遍渲染

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 48 | 高动态范围 | [HDR](https://learnopengl.com/Advanced-Lighting/HDR) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L188) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/48.png) |
| 49 | 泛光 | [Bloom](https://learnopengl.com/Advanced-Lighting/Bloom) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L190) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/49.png) |
| 50 | 延迟着色 | [Deferred Shading](https://learnopengl.com/Advanced-Lighting/Deferred-Shading) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L192) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/50.png) |
| 51 | 屏幕空间环境光遮蔽 | [SSAO](https://learnopengl.com/Advanced-Lighting/SSAO) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L194) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/51.png) |

## PBR

### 材质与环境光

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 52 | 金属度与粗糙度 | [Theory](https://learnopengl.com/PBR/Theory) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L198) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/52.png) |
| 53 | 微表面直接光照 | [Lighting](https://learnopengl.com/PBR/Lighting) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L200) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/53.png) |
| 54 | 漫反射环境光 | [Diffuse irradiance](https://learnopengl.com/PBR/IBL/Diffuse-irradiance) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L202) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/54.png) |
| 55 | 镜面环境光 | [Specular IBL](https://learnopengl.com/PBR/IBL/Specular-IBL) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L204) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/55.png) |

## 实战

### 调试与文字

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 56 | 定位绘制错误 | [Debugging](https://learnopengl.com/In-Practice/Debugging) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L208) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/56.png) |
| 57 | 文字渲染 | [Text Rendering](https://learnopengl.com/In-Practice/Text-Rendering) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L210) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/57.png) |

### 星港巡航

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 58 | 星港巡航 | [Breakout](https://learnopengl.com/In-Practice/2D-Game/Breakout) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L214) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/58.png) |
| 59 | 搭建固定步长循环 | [Setting up](https://learnopengl.com/In-Practice/2D-Game/Setting-up) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L216) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/59.png) |
| 60 | 绘制精灵 | [Rendering Sprites](https://learnopengl.com/In-Practice/2D-Game/Rendering-Sprites) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L218) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/60.png) |
| 61 | 读取关卡 | [Levels](https://learnopengl.com/In-Practice/2D-Game/Levels) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L220) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/61.png) |
| 62 | 能量球运动 | [Ball](https://learnopengl.com/In-Practice/2D-Game/Collisions/Ball) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L222) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/62.png) |
| 63 | 检测碰撞 | [Collision detection](https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-detection) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L224) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/63.png) |
| 64 | 碰撞响应 | [Collision resolution](https://learnopengl.com/In-Practice/2D-Game/Collisions/Collision-resolution) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L226) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/64.png) |
| 65 | 粒子尾迹 | [Particles](https://learnopengl.com/In-Practice/2D-Game/Particles) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L228) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/65.png) |
| 66 | 离屏后处理 | [Postprocessing](https://learnopengl.com/In-Practice/2D-Game/Postprocessing) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L230) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/66.png) |
| 67 | 收集增益 | [Powerups](https://learnopengl.com/In-Practice/2D-Game/Powerups) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L232) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/67.png) |
| 68 | 碰撞音效 | [Audio](https://learnopengl.com/In-Practice/2D-Game/Audio) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L234) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/68.png) |
| 69 | 绘制计分板 | [Render text](https://learnopengl.com/In-Practice/2D-Game/Render-text) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L236) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/69.png) |
| 70 | 星港巡航 · 完整挑战 | [Final thoughts](https://learnopengl.com/In-Practice/2D-Game/Final-thoughts) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L238) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/70.png) |

## 技术专题

### 透明与骨骼

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 71 | 透明物体的顺序依赖 | [OIT · Introduction](https://learnopengl.com/Guest-Articles/2020/OIT/Introduction) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L242) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/71.png) |
| 72 | 加权混合透明 | [OIT · Weighted Blended](https://learnopengl.com/Guest-Articles/2020/OIT/Weighted-Blended) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L244) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/72.png) |
| 73 | 骨骼蒙皮 | [Skeletal Animation](https://learnopengl.com/Guest-Articles/2020/Skeletal-Animation) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L246) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/73.png) |

### 场景与曲面

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 74 | 级联阴影 | [Cascaded Shadow Maps](https://learnopengl.com/Guest-Articles/2021/CSM) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L250) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/74.png) |
| 75 | 场景图 | [Scene Graph](https://learnopengl.com/Guest-Articles/2021/Scene/Scene-Graph) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L252) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/75.png) |
| 76 | 视锥剔除 | [Frustum Culling](https://learnopengl.com/Guest-Articles/2021/Scene/Frustum-Culling) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L254) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/76.png) |
| 77 | 高度场地形 | [Height map](https://learnopengl.com/Guest-Articles/2021/Tessellation/Height-map) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L256) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/77.png) |
| 78 | 自适应曲面细分 | [Tessellation](https://learnopengl.com/Guest-Articles/2021/Tessellation/Tessellation) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L258) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/78.png) |
| 79 | 隔离绑定状态 | [Direct State Access](https://learnopengl.com/Guest-Articles/2021/DSA) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L260) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/79.png) |

### 并行计算与光照

| 课号 | 示例 | LearnOpenGL 教程 | OpenGL ES 参考 |
| --- | --- | --- | --- |
| 80 | 并行更新二维网格 | [Compute Shaders · Introduction](https://learnopengl.com/Guest-Articles/2022/Compute-Shaders/Introduction) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L264) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/80.png) |
| 81 | 多尺度泛光 | [Phys. Based Bloom](https://learnopengl.com/Guest-Articles/2022/Phys.-Based-Bloom) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L266) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/81.png) |
| 82 | 矩形面光源 | [Area Lights](https://learnopengl.com/Guest-Articles/2022/Area-Lights) | [原课](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m#L268) · [渲染图](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/docs/iphone/82.png) |
