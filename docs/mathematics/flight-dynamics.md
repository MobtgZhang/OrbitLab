# 轨道设计、摄动、共振与相对论

[实验索引](../../README.md#laboratories) · [基础模型](models.md) · [算法与求根](../algorithms/methods.md)

## 1. 转移是边值问题，不是初值问题

给定初始速度可用 Kepler 方程传播；Lambert 问题反过来指定位置 $\mathbf r_1,\mathbf r_2$ 和时间 $\Delta t$，要求速度。最简单的对照是同面圆轨道间的 Hohmann 转移：两次切向冲量把圆轨道接到一条近、远拱点分别位于两圆的椭圆。由 $r_p+r_a=2a$ 得转移半长轴 $a_t=(r_1+r_2)/2$，由能量等式得

$$
v(r)=\sqrt{\mu\left(2/r-1/a_t\right)},\qquad t_{12}=\pi\sqrt{a_t^3/\mu}.
$$

减去相应圆速度就得带符号的切向速度改变量；推进预算相加的是两次**绝对值**，不会因降轨而得到负开销。双椭圆增加中间远拱点和两段半椭圆飞行；远拱点的慢速可降低改变轨道能量分配的代价，但更长的飞行时间不能从预算里抹掉。纯平面变化只改变速度方向，两个等长速度向量的差形成弦，所以 $\Delta v=2v\sin(\Delta i/2)$。

一般 Lambert 解用 Kepler 流的线性组合 $\mathbf r_2=f\mathbf r_1+g\mathbf v_1$。一旦由标量飞行时间方程求出 $f,g$，即可反解 $\mathbf v_1=(\mathbf r_2-f\mathbf r_1)/g$。相同端点之间，短弧与长弧有不同的有向转角；多圈分支的时间函数在两个椭圆奇点之间存在最小值，指定更长时间通常有两个根。仓库用 `lower_z` / `upper_z` 区分根在最小值两侧的位置，用独立的通用变量传播检查末端。多圈情况下缩小末端误差不能识别分支，必须同时记录方向、圈数和选中的根区间。近共线端点不能可靠地确定转移平面，当前实现明确拒绝。

## 2. 从日心速度到发射窗口

对于每个出发日和飞行时间，先算抵达日；插值地球出发状态和火星抵达状态后解日心 Lambert 问题。两端的超曲线余速是转移速度减行星速度的**向量差**：

$$
\mathbf v_{\infty,d}=\mathbf v_{L,d}-\mathbf v_E,
\qquad C_3=\|\mathbf v_{\infty,d}\|^2.
$$

在行星中心模型中，双曲线比能为 $v_\infty^2/2$。故停车半径 $r_p$ 处的双曲线近拱点速度为 $\sqrt{v_\infty^2+2\mu_p/r_p}$；它与圆速度 $\sqrt{\mu_p/r_p}$ 的差是**切向对准**假设下的注入或捕获预算。日心 $C_3$ 不等于火箭消耗，也不能单凭它选抵达条件。`mission_scan` 在可行网格节点比较总预算和飞行天数：若另一点两个量均不大、至少一个严格更小，则该点被支配。画出的 Pareto 前沿因此是离散网格与选中 Lambert 分支的结果，不是连续全局最优。日心拼接、省略任务约束和星历插值误差也与 Lambert 末端闭合误差不同。

## 3. 摄动模型：原点会加速，守恒量也会改变

### 第三体与阻力

设 $\mathbf R$ 为第三体相对中心的位置，$\mathbf r$ 为航天器相对中心的位置。第三体先分别吸引航天器与原点，然后相减：

$$
\mathbf a_3=\mu_3\left(\frac{\mathbf R-\mathbf r}{\|\mathbf R-\mathbf r\|^3}-\frac{\mathbf R}{R^3}\right)
  =\frac{\mu_3}{R^3}(3\hat{\mathbf R}\hat{\mathbf R}^T-I)\mathbf r+O(\mu_3\|\mathbf r\|^2/R^4).
$$

领头项沿源方向拉伸、横向压缩，解释了为什么远处的加速度本身很大时，相对轨道仍可能只感到小潮汐。`perturbed_orbit` 使用左边的精确差，不使用展开。大气阻力采用指数密度与共转气体：$\mathbf u=\mathbf v-\boldsymbol\omega\times\mathbf r$，$\mathbf a_D=-\tfrac12\rho(C_D A/m)\|\mathbf u\|\mathbf u$。因此 $\mathbf u\cdot\mathbf a_D\le0$；不能把它直接替换成对惯性机械能的普遍单调性命题，因为惯性功率用的是 $\mathbf v$。应使用速度相关的传播器，标准位置力 Verlet 不适用。

### 扁率与升交点进动

令 $r=\|\mathbf r\|$、$s=z/r$，二阶带谐势为 $V_2=\mu J_2 R^2(3s^2-1)/(2r^3)$。取 $-\nabla V_2$ 得

$$
\mathbf a_{J_2}=\frac{3J_2\mu R^2}{2r^5}\begin{pmatrix}x(5s^2-1)\\y(5s^2-1)\\z(5s^2-3)\end{pmatrix}.
$$

对近 Kepler 椭圆，$z/r=\sin i\sin(\omega+\nu)$，$dt=r^2d\nu/h$。以时间加权平均一圈，二倍角项积分为零，得到 $\langle V_2\rangle=\mu J_2R^2(1-3\cos^2 i)/[4a^3(1-e^2)^{3/2}]$。升交点经度 $\Omega$ 的正则共轭量是 $h_z=h\cos i$；固定 $a,h$ 对 $h_z$ 求导，即得

$$
\dot\Omega= -\frac32 nJ_2(R/p)^2\cos i,\qquad p=a(1-e^2).
$$

这是首阶**平均**速率，不是每个采样点的瞬时速率。拟合前先展开交点角，避免 $2\pi$ 跳变。顺行低倾角时回归，极轨处首阶项为零；赤道轨道的节点本身不唯一。轨道迹线另将惯性角减去均匀自转角，纬度是地心纬度，不是参考椭球的测地纬度。

## 4. 共振需要一个角，而不只是两个周期

在一阶 $(j+1):j$ 例中，可取临界角 $\phi=(j+1)\lambda_{\rm out}-j\lambda_{\rm in}-\varpi$。把 Kepler 频率 $n\propto a^{-3/2}$ 代入，忽略慢的拱线进动，给出名义比值 $a_{\rm out}/a_{\rm in}\approx[(j+1)/j]^{2/3}$。这只定位可能出现共振的位置，不能说明临界角有无约束。保留一项谐波后，局部缩放模型为

$$
H(I,\phi)=I^2/2-k\cos\phi,\quad \dot\phi=I,\quad \dot I=-k\sin\phi.
$$

$\phi=0$ 处线性化给 $\ddot\phi+k\phi=0$，而 $\pi$ 处是不稳定鞍点，能量 $H=k$ 的分界线把振荡与绕全部角度的循环分开。在振荡区，展开角在单个中心附近受限；循环轨道的展开角持续增加或减小。图上的折返可能受有限时间窗口影响，尤其分界线附近的慢运动；FFT 峰也必须结合临界角轨迹和观测长度阅读。三体 Laplace 示例改用 $\lambda_{\rm Io}-3\lambda_{\rm Europa}+2\lambda_{\rm Ganymede}$ 并以 $\pi$ 为稳定中心。小行星示例是另一个受圆形木星扰动的软化模型，只扫描有限时域偏心率最大变化，不等于复现真实 Kirkwood 空隙的种群演化。

## 5. 1PN：为什么一个很小的力会积累为明显进动？

在静态球对称中心、弱场和试验粒子极限中，Schwarzschild 的轨道方程可写作 $u''+u=\mu/h^2+3\mu u^2/c^2$，$u=1/r$，撇是平面极角导数。把 Newton 解 $u_0=(1+e\cos\theta)/p$ 代入小修正项，平方项中同频强迫为 $6\mu e\cos\theta/(p^2c^2)$。由于 $(d^2/d\theta^2+1)(\theta\sin\theta)=2\cos\theta$，该项生成 $3\mu e\theta\sin\theta/(p^2c^2)$。它正是缓慢移动相位 $e\cos[(1-3\mu/(pc^2))\theta]/p$ 的首阶展开，因而

$$
\Delta\omega=\frac{6\pi\mu}{pc^2}\quad\text{每一圈},\qquad p=a(1-e^2).
$$

实验不直接积分上述解析角方程，而是在同一初值下比较 Newton 与代码中的 Cartesian 1PN 加速度。$\mathbf r\cdot\mathbf v$ 是 $r^2/2$ 的导数，于是近日点由该量从负到正的过零定位。对历次近日点的展开角作时间拟合，再换算到角秒/儒略世纪，结果才与首阶速率可比。收紧容差和步长，核对 Newton 对照应接近零；不能用两条看似重合的几何轨道替代这项测试。约 43 角秒/世纪只指水星的该相对论贡献，不是太阳系全部摄动，也不是实测总进动。放大倍率选项通过减小模型的有效 $c^2$ 实现，不应拿放大结果当作真实预测。
