# Lagrange Lab：鞍点、周期轨道与地月输运

**主问题：** 一个零速度通道允许通过时，哪些近邻轨道真的往通道方向离开？一条轨道闭合得很好，为什么仍可能极不稳定？本实验在同一个地月 CR3BP 中，用能量几何、局部谱和周期轨道的流形分别回答这两类问题。

[数学推导](../../docs/mathematics/cr3bp.md) · [数值验收](expected_results.md) · [复现教程](../../docs/tutorials/first-run.md#read-the-lagrange-atlas)

## 图谱导览

| 图 | 先看哪里 |
| --- | --- |
| `potential.png` | 从五个平衡点定位到 L1 局部。透视中的竖向势差放大 3 倍；下方等值线在临界鞍点附近交叉，L1 的线性谱另有一对实根。 |
| `hill.png` | 按 Jacobi 常数从高到低读前三格：两颈都闭合、只开 L1、L1 和 L2 都开。右下把直接求根的颈口半宽与局部平方根律叠在一起。 |
| `routh.png` | 两条平面频率在 3.85209% 汇合，随后出现增长模态；对比解析曲线与数值特征值。地月质量比约 1.2151%。 |
| `family.png` | 同时看空间、侧视和俯视，区分围绕 L1 的平面 Lyapunov 轨道与北侧 Halo。右下是以初始高度为参数得到的 $C_J$，不是固定能量扫描。 |
| `floquet.png` | 左上放大单位圆邻域，每条轨道的最大模乘子不在这一格显示；右上按各自的模长排序画出全部六个乘子，保留单位模附近的重数，同一序号若有两个重叠标记表示两条轨道的模长在该尺度下难以区分。下方比较 Halo 延拓中的增长率与放大倍数。 |
| `manifolds.png` | 青色虚线为稳定方向反向传播，橙色实线为不稳定方向正向传播。下方是两张首交截面的 $(y,z)$ 投影，不是任意轨迹交叉或连接的证明。 |
| `stm.png` | 小扰动差分与变分 STM 的误差先按一阶、二阶下降，再受舍入与求解容差限制；右侧独立检查一圈内的 Jacobi 漂移。仅为对数绘图把低于机器 epsilon 的漂移抬至 epsilon。 |

## 运行

```bash
make run LAB=lagrange
octave-cli -q --eval "startup; orbitlab('lagrange',struct('theme','dark','formats',{{'png','svg','pdf'}},'animate',true));"
```

从终端输出的 `results/lagrange/<run_id>/` 打开图，原始数据见 `states.mat`，检查量见 `metrics.csv`；可选 MP4 以同一归一化相位对比两条周期不同的轨道，不是两个物体按同一物理时钟飞行。也可在 OrbitLab 工作台选择 `lagrange`，用鼠标拖动原生三维面板。批处理导出的三维面板采用固定正交投影。

默认从两份随仓库保存的 [JPL 目录](https://ssd-api.jpl.nasa.gov/doc/periodic_orbits.html) 各取最后一行；北侧 L1 Halo 以 `continuation_step = -0.006` DU 向下延拓，`continuation_count = 7` 含种子。`manifold_phases = 12` 为一周期内从输出网格均匀选取的相位数，不重复周期端点。每个相位、每个实双曲方向沿正负两侧各取 `manifold_displacement = 1e-5` 的六维归一化微扰，最多传播 `manifold_time = 6.5` TU，遇第一个截面交点即停止。缩短传播时间会减少命中点，不代表流形消失。

**边界：** 所有图以理想化地月旋转系作解释，不包含真实月球轨道偏心率、太阳摄动或站位维持；局部参数延拓不等于穷尽整个族，有限时域流形折线也不是精确输运边界。
