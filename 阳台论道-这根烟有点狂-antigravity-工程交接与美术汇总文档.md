# 《阳台论道：这根烟有点狂》Antigravity 工程交接与美术汇总文档

> **文档用途**：直接导入 Antigravity 作为项目上下文（Context），用于初始化 Unity 6 跨平台工程、生成核心 C# 逻辑/Shader 代码、对接 Blender 3D 资产管线。\
> **目标平台**：Windows / macOS / iOS / Android（四端原生编译 + 跨端云存档）\
> **推荐引擎**：Unity 6 (6000.x LTS) + URP 17 (Forward+)\
> **单局目标时长**：6 分 00 秒 \~ 7 分 30 秒（三支烟递进心流结构）

---

## 一、 已生成美术资产清单与视觉风格锚定（16 张参考图映射）

本项目的美术基调已通过以下 16 张参考图严格锁定为\*\*【高精度风格化写实（High-Detail Stylized Realism）】\*\*：写实级 PBR 环境材质（铁锈、湿水泥、霓虹、油烟、冰霜）+ 精致美漫/皮克斯比例的夸张喜剧角色 + 电影级冷暖撞色打光。

### 1. 已定稿 3D 场景参考（8 / 10）

| 场景编号 | 场景名称 | 核心视觉锚点（Blender 建模与打光依据） | 状态 |
| :--- | :--- | :--- | :--- |
| **Scene_01** | 城中村“一线天”握手楼阳台 | 铁锈防盗网、湿水泥地、塑料红蓝凳、对面 1.5 米近距楼体、冷青夜色与室内暖黄光撞色 | 已出图 |
| **Scene_02** | CBD 写字楼 28 层消防天台 | 金属护栏、红色“安全出口”应急灯、红牛空罐烟灰缸、赛博冷蓝摩天大楼霓虹夜景 | 已出图 |
| **Scene_03** | 过年老家自建房二楼露台 | 白蓝瓷砖外墙、水泥罗马柱、屋檐挂满腊肉香肠、大红灯笼、远处乡村烟花 | 已出图 |
| **Scene_04** | 陆家嘴江景大平层露台 | 270° 玻璃护栏、防腐木地板、藤编沙发、水晶烟灰缸与威士忌、璀璨东方明珠江景 | 已出图 |
| **Scene_05** | 大学男生宿舍 6 楼狭长阳台 | 水泥矮墙、成排空泡面桶、头顶挂满球衣短裤、对面宿舍楼与楼下操场路灯 | 已出图 |
| **Scene_06** | 深夜大排档二楼塑料棚 | 红蓝白彩条防雨布、满地花生壳与啤酒箱、烤串油烟体积雾、高饱和夜市霓虹招牌 | 已出图 |
| **Scene_07** | 北方零下 20 度老小区飘窗 | 结满冰花与冰溜子的铁窗框、窗台大白菜与冻梨、军绿棉门帘透出室内暖气白雾 | 已出图 |
| **Scene_10** | 国际空间站外挂加压阳台 | 科幻金属舱壁与金色隔热层、全景弧形观测窗、窗外蔚蓝地球晨昏线与太阳能帆板 | 已出图 |

### 2. 已定稿角色 A-Pose 三视图与表情参考（6 张）

| 资产编号 | 角色名称 | 对应场景 | 外形与建模要点（Blender 雕刻/拓扑依据） | 状态 |
| :--- | :--- | :--- | :--- | :--- |
| **Char_01** | 合租室友阿强 | Scene_01 | 黑框眼镜、灰色宽松 T 恤、深灰运动裤、蓝色拖鞋（豆包型捧哏） | A-Pose 三视图已出 |
| **Char_01_Exp** | 阿强四联微表情 | Scene_01 | 礼貌微笑 / 挑眉怀疑 / 瞳孔地震张嘴 / 斗鸡眼头顶冒烟宕机（形态键雕刻基准） | 4 联表情图已出 |
| **Char_02** | 卷王总监 Kevin | Scene_02 | 精致油头、卷袖白衬衫、胸挂工牌、西裤皮鞋、略带职场死感 | A-Pose 三视图已出 |
| **Char_05** | 下铺室友老吴 | Scene_05 | 鸡窝头、绿色连帽卫衣、条纹运动裤、混搭人字拖 | A-Pose 三视图已出 |
| **Char_06** | 光头彪哥 | Scene_06 | 光头胡茬、花衬衫敞怀、大金链、左臂满花臂纹身、大肚腩短裤人字拖 | A-Pose 三视图已出 |
| **Char_07** | 东北大爷老赵 | Scene_07 | 雷锋帽、黑框眼镜、毛领军大衣、花毛衣、雪地靴 | A-Pose 三视图已出 |

### 3. 已定稿第一人称实机情况图（2 张）

* **Gameplay_01（悬灰与窗外魔改）**：左手戴大金表握燃烧的纯铜 Zippo，右手夹超长弯曲悬灰香烟，烟圈飘向惊呆的阿强，窗外楼顶发射透明胶带手搓土火箭。
* **Gameplay_02（抓包潜行危机）**：顶部红色警报 `SUSPICION: 92% (DOOR OPENING!)`，背后磨砂拉门透出查岗人影，右手快速藏烟至栏杆外侧，左手抄起绿色浇花壶假装淡定浇花。

---

## 二、 待补全资产清单（Blender / 360° 全景制作规格）

以下为尚未出图的剩余资产，后续在 Blender 制作或补充 AI 参考时严格对齐上述风格：

1. **待补全场景（2 个）**：
   * `Scene_08`：五星级海景度假酒店无边泳池阳台（无边泳池水波焦散、轻纱幔帐、夜间海面月光游艇）。
   * `Scene_09`：绿皮硬卧火车车厢连接处（斑驳绿铁皮、震动钢板缝、翻盖不锈钢烟灰盒、闪烁顶灯、窗外飞驰夜景）。
2. **待补全角色 A-Pose 三视图（5 个）**：
   * `Char_03`：表哥大壮（亮面黑羽绒服）+ 七大姑（端搪瓷杯）—— 场景 03
   * `Char_04`：投资人老陈（金丝眼镜、羊绒披肩、雪茄）—— 场景 04
   * `Char_08`：网红博主 Chloe（晚礼服、反光墨镜、云台自拍杆）—— 场景 08
   * `Char_09`：神秘西装中年人（笔挺旧西装、掉漆密码箱）—— 场景 09
   * `Char_10`：硅基外星观察员 X-09（反光外骨骼宇航服、面罩内发光情绪星云）—— 场景 10
3. **360° 环境全景天空盒规范（Equirectangular 8K HDRI）**：
   * 每个场景均需在 Blender 中渲染或配齐 **1 张 8192×4096（2:1 比例）360° 等距柱状投影夜景 HDRI**，用于 Unity Skybox 远景渲染与全局 PBR 环境反射（IBL），确保玻璃、手表、打火机与眼球角膜反射真实的对应场景夜景。

---

## 三、 核心玩法系统与数学模型（供 Antigravity 编码实现）

### 1. 四维联动核心循环

1. **物理抽烟微操**：防风点火 → 轻抿/深度肺吸（子弹时间 $0.4\text{x}$，超 2.5s 触发呛咳）→ 悬灰平衡（仰角 $\theta_{tilt}$ 控力矩）→ 极限红区弹灰（露表暴击 $\times 1.5$）→ 定向吐烟圈（遮蔽听众视野 4.5s 冻结露馅）→ 危机藏烟。
2. **肉鸽卡牌构筑**：四大流派（科技风口 / 隐世豪门 / 江湖沧桑 / 已读乱回抽象），24 张卡组，每轮吸气后抽取 4 张拼接连招。
3. **灵魂质询辩论**：露馅值突破 45% 与 75% 触发 4 秒四选一反制（顺杆猛吹 / 已读乱回 / 吐烟糊脸 / 职场 PUA）。
4. **突发危机 QTE & 26 个隐藏彩蛋**：查岗三连 QTE、散烟礼仪、妖风/滴水/隧道/暴雪干扰、哈基米护法与窗外三阶段魔改（30% / 70% / 100%）。

### 2. 核心物理与数值公式

* **烟丝燃烧速率（mm/s）**：

  $$
  V_{burn} = 0.28 \times (1 + 3.5 \cdot I_{power}) \times (1 + 0.12 \cdot W_{speed}^2) \times M_{item}
  $$
* **烟灰断裂扭矩判定**：

  $$
  \tau_{current} = \frac{1}{2} \rho_{ash} g L_{ash}^2 \cos(\theta_{tilt}) + C_{wind} W_{speed} L_{ash} + C_{shake} A_{tremor}
  $$
* **单轮吹牛逼格结算**：

  $$
  \Delta \text{逼格分} = \left( \sum_{i=1}^{n} B_i + S_{action} \right) \times M_{ash} \times M_{synergy} \times M_{combo} \times M_{crit}
  $$

  其中 $M_{ash} = 1.0 + 0.08 \times L_{ash}(\text{mm})$（上限 $3.2\text{x}$）。

---

## 四、 Unity 6 推荐工程目录结构（Antigravity 初始化蓝图）

```text
Assets/
├── _Project/
│   ├── Art/
│   │   ├── Characters/          # Blender 导出 FBX（含 ARKit 52 + 12 喜剧 BlendShapes）
│   │   ├── Environments/        # Scene_01 ~ Scene_10 模块化阳台与 360° HDRI Skybox
│   │   ├── FirstPersonHands/    # 4K 第一人称双手、Zippo、手表、香烟分段网格
│   │   └── Shaders/
│   │       ├── SG_CigaretteBurn.shadergraph      # 程序化燃烧 5 过渡带 + 火星 HDR
│   │       ├── SG_Smoke6Way.shadergraph          # 6-Way 体积光烟雾 + 软粒子
│   │       └── SG_SkinFastSSS.shadergraph        # 指尖/耳廓透光次表面散射
│   ├── Audio/                   # Wwise/FMOD ASMR 拟音与四态动态配乐
│   ├── Configs/                 # JSON / ScriptableObject（10 关卡、40+ 卡牌、26 彩蛋）
│   ├── Scenes/                  # Boot / MainMenu / Balcony_01 ~ Balcony_10
│   └── Scripts/
│       ├── Core/                # GameManager, MatchTimer(360s), SaveCloudService(EOS)
│       ├── Input/               # CrossPlatformInputRouter (键鼠 / 手柄 / 触屏+陀螺仪)
│       ├── Mechanics/
│       │   ├── CigarettePhysics.cs      # 燃烧速率、烟灰扭矩、断裂刚体生成
│       │   ├── SmokeRingEmitter.cs      # 吐烟圈轨迹识别与听众视野遮挡
│       │   └── CrisisQTEController.cs   # 查岗/藏烟/浇花/宿管手电筒 QTE
│       ├── CardSystem/          # DeckManager, ComboCalculator, RelicSystem
│       ├── NPC/                 # ListenerAI, BlendShapeDriver, InterrogationSystem
│       └── UI/                  # DiegeticHUD, CardFanTray, RatingPosterGenerator
```

---

## 五、 给 Antigravity 的首阶段执行指令（可直接复制运行）

> **Prompt for Antigravity**：\
> 请基于本文档架构，按以下顺序推进项目开发：
>
> 1. **初始化工程框架**：创建 `Assets/_Project/Scripts` 下的核心目录，搭建 `GameManager` 状态机（主菜单 → 3 支烟 6 分钟局内循环 → 质询/危机中断 → 从夯到拉结算）。
> 2. **实现核心物理脚本**：编写 `CigarettePhysics.cs`，精确实现文档第三章中的燃烧速率公式与烟灰扭矩断裂公式，并绑定实时点光源强度随吸气强度 `_InhalePower` 动态变化。
> 3. **搭建跨平台输入层**：基于 Unity New Input System 编写 `CrossPlatformInputRouter.cs`，统一封装 Windows/macOS 键鼠、手柄与 iOS/Android 触屏+陀螺仪控灰接口。
> 4. **生成数据配置表**：创建 `CardData`、`LevelConfig` 的 ScriptableObject 与 JSON 加载器，先录入第 1 关（城中村握手楼）与首批 16 张代表卡牌跑通连招倍率计算。
> 5. **编写核心 Shader 框架**：生成 URP 17 兼容的香烟程序化燃烧 Shader（支持电子养生模式一键替换）与双相机堆叠（Base + Overlay Hand Camera）配置脚本。