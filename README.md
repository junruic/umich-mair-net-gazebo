# UMich M-Air Net in Gazebo

[下载场景 ZIP](https://github.com/junruic/umich-mair-net-gazebo/releases/latest)

![Gazebo Classic 中的 M-Air Net 场景](docs/mair-net-preview.png)

场景以 UMich 的 2017 年 M-Air 施工图为依据。解压后保留整个 `mair-gazebo` 目录。运行命令的系统需要已经安装对应版本的 Gazebo。场景资产都在包内，加载时无需从 Gazebo Fuel 下载模型。

| 项目 | 场景坐标或尺寸 |
| --- | --- |
| 场地标称净尺寸 | 东西宽 24.384 m，南北长 36.576 m，顶网高 15.240 m |
| 世界坐标 ENU | X 向东，Y 向北，Z 向上。草地中心为 `(0, 0, 0)` |
| 围网内表面 | `x = ±12.192 m`、`y = ±18.288 m`、`z = 15.240 m` |
| 地理参考 | 经纬度 `42.2944444, -83.7104444` 沿用 M-Fly 的示例起飞点，海拔取 272 m，供 SITL 使用。真实场地的配准和海拔基准需另行测量 |
| 周边 | 北侧双开设备门、北侧与南侧人员门、北侧控制棚、石带、步道及西侧 Space Research Building 的简化外形 |

## 单独打开场景

在解压后的目录运行其中一条。

```bash
./launch.sh classic
./launch.sh harmonic
```

Harmonic 无界面模式用 `./launch.sh harmonic -s -r`。本机 macOS 的 Harmonic 图形端未能加载 OGRE2 的 Metal 渲染插件，场景预览使用 Gazebo Classic。

## 接入已有的 M-Fly / PX4 SITL

在当前可运行 PX4 SITL 的 Linux / WSL 环境中解压这份包。将下面的 `MAIR` 改成该环境里解压后的绝对路径，然后在 **PX4-Autopilot** 根目录运行对应命令。先退出正在运行的上一套仿真。

### Gazebo Classic 11

```bash
MAIR="/absolute/path/to/mair-gazebo"
export GAZEBO_MODEL_PATH="$MAIR/models${GAZEBO_MODEL_PATH:+:$GAZEBO_MODEL_PATH}"
PX4_SITL_WORLD="$MAIR/worlds/mair_net.world" make px4_sitl gazebo-classic
```

如果沿用已有的仿真机型，把最后的 `gazebo-classic` 换成你实际使用的 target，例如 `gazebo-classic_standard_vtol`。PX4 启动 Gazebo 时会直接载入 M-Air。已有的 `PX4_HOME_LAT`、`PX4_HOME_LON`、`PX4_HOME_ALT` 会覆盖世界文件中的地理参考。[PX4 Classic 自定义 world 文档](https://docs.px4.io/main/en/sim_gazebo_classic/index#loading-a-specific-world)

### Gazebo Harmonic

在一个终端中，用你当前 PX4 checkout 的机型目录启动场景。

```bash
MAIR="/absolute/path/to/mair-gazebo"
export GZ_SIM_RESOURCE_PATH="$PWD/Tools/simulation/gz/models${GZ_SIM_RESOURCE_PATH:+:$GZ_SIM_RESOURCE_PATH}"
"$MAIR/launch.sh" harmonic -r
```

在同一环境的另一个终端里，从 PX4-Autopilot 根目录运行以下命令。X500 会在草地中心上方 0.25 m 生成。

```bash
PX4_GZ_STANDALONE=1 PX4_GZ_WORLD=mair_net \
  PX4_GZ_MODEL_POSE="0,0,0.25,0,0,0" make px4_sitl gz_x500
```

[PX4 Gazebo 独立模式和生成位姿文档](https://docs.px4.io/main/en/sim_gazebo_gz/)

## 验证范围

Gazebo Classic 11.15 和 Gazebo Harmonic 8.16 都完成了场景加载。用测试球分别验证四面围网、顶网和地面的碰撞。PX4 章节给出接入命令，完整的 PX4 飞行未在这台机器上测试。

## 图纸依据和仿真假设

- **A-101（PDF 第 8 页）、S-101（第 5 页）**用于确定矩形边界、10 根柱的柱网、设备门和人员门、控制棚、铺地及建筑相对位置。
- **A-102（第 9 页）**用于核对 50 ft 顶网高度、控制棚剖面和外形。另参考 UMich 官网的场地照片确定草地、立柱和周边建筑的外观。照片可能反映后期改建，柱位以施工图为准。
- 地面取平面，网面取张紧形状。网眼间距、绳径、柱径、灯具和部分材料做了视觉近似。控制棚、步道和临近建筑保留了主要外形。
- 四面围网和顶网使用连续的静态碰撞体，两类门在场景中关闭。碰撞用来约束飞行边界。网的弹性、真实接触响应、动捕和天气没有建模。视觉相机可看到网眼，碰撞式测距和渲染式测距对网面的响应可能不同。
- 如需调整几何，编辑 `build_scene.py`，然后运行 `python3 build_scene.py`。已生成的 SDF、world 和 OBJ 可以直接使用。

[UMich M-Air Net 官网](https://www.robotics.umich.edu/about/facilities/m-air-net/) · [官方施工图](https://www.robotics.umich.edu/pdf/m-air-schematics.pdf#page=8)
