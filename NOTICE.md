# 代码与素材来源

## LearnOpenGLES

LearnMetal 按 [zhangsirong/LearnOpenGLES 的 fe6125c 版本](https://github.com/zhangsirong/LearnOpenGLES/tree/fe6125c53e8db756ce776cff35b608b8ad63178e)
移植。原仓库的 [MIT 声明](LICENSE) 随项目保留。

- 课程标题、分组和练习来自 [LSLesson.m](https://github.com/zhangsirong/LearnOpenGLES/blob/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LSLesson.m)，按 Metal 的 API、坐标系和渲染流程改写了说明。
- [Windmill.obj](CourseData/Windmill.obj)、[Windmill.mtl](CourseData/Windmill.mtl) 和 [Orbits.json](CourseData/Orbits.json) 来自原项目的 [Labs/Models](https://github.com/zhangsirong/LearnOpenGLES/tree/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/Labs/Models)，原样保留。
- 部分光照公式、场景参数、星港巡航的美术与规则、短音效算法、渲染测试参考原项目的 [Labs](https://github.com/zhangsirong/LearnOpenGLES/tree/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/Labs) 及其着色器。绘制改用 Swift、MetalKit 和 Metal Shading Language。
- 字形在设备上用 Core Text 生成，未分发字体文件。目录预览来自本工程的 Metal 真机输出。

## LearnOpenGL

© Joey de Vries · [LearnOpenGL](https://learnopengl.com/) · [@JoeyDeVriez](https://twitter.com/JoeyDeVriez)

项目中的木箱、笑脸、镜面反射率和字符贴图从
[LearnOpenGLES 的 Resource 目录](https://github.com/zhangsirong/LearnOpenGLES/tree/fe6125c53e8db756ce776cff35b608b8ad63178e/LearnOpenGLES/LearnOpenGLES/LearnOpenGLES/Resource)
原样沿用。相关原教程与文件如下。

| 教程 | 资源 |
| --- | --- |
| [Textures](https://learnopengl.com/Getting-started/Textures) | [container.jpg](CourseData/container.jpg) · [awesomeface.png](CourseData/awesomeface.png) |
| [Lighting maps](https://learnopengl.com/Lighting/Lighting-maps) | [container2.png](CourseData/container2.png) · [container2_specular.png](CourseData/container2_specular.png) · [matrix.jpg](CourseData/matrix.jpg) |

按 [LearnOpenGL 的署名与许可说明](https://learnopengl.com/About)，站点图片与视频采用
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)，原站代码示例除另有说明外采用
[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)。也可查看[原教程代码许可](https://github.com/JoeyDeVries/LearnOpenGL/blob/master/LICENSE.md)。
第三方作品保留各自的许可和署名，仓库的 MIT 声明不改变这些条款。
