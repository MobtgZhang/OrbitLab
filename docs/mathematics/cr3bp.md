# 圆型限制性三体问题：从鞍点到流形

[实验与图谱](../../experiments/05_lagrange/README.md) · [数值验收](../../experiments/05_lagrange/expected_results.md) · [庞加莱截面与混沌](chaos.md)

## 1. 为什么旋转系里会出现平衡点？

两主星质量为 $m_1\ge m_2>0$，彼此作圆形运动；第三体不反作用于主星。取长度单位 DU 为主星间距 $a$，时间单位 TU 为 $1/n$，其中 $n^2=G(m_1+m_2)/a^3$。所以一次主星公转是 $2\pi$ TU，速度单位是 DU/TU。归一化质量为 $1-\mu,\mu$，其中 $\mu=m_2/(m_1+m_2)$，不是二体章节的引力参数。质心在原点，主星固定于 $q_1=(-\mu,0,0)$、$q_2=(1-\mu,0,0)$。

由惯性坐标 $Q=R_z(t)q$ 求两次导数：

$$
R_z^{-1}\ddot Q=\ddot q+2\hat z\times\dot q+\hat z\times(\hat z\times q).
$$

代入牛顿引力，将向心项移到右边，令 $d_i=q-q_i$、$r_i=\|d_i\|$，可得

$$
\Omega=\frac{x^2+y^2}{2}+\frac{1-\mu}{r_1}+\frac{\mu}{r_2},\qquad
\dot X=f(X)=\binom{v}{\nabla\Omega+Bv},\quad
B=\begin{pmatrix}0&2&0\\-2&0&0\\0&0&0\end{pmatrix}.
$$

因此“静止”指 $v=0$ 的共转状态，在惯性系里仍沿圆运动。$\Omega$ 采用上述正号约定，不是惯性系引力势能。`cr3bp_potential` 实现 $\Omega$、梯度和 Hessian；`cr3bp` 用它们构造六维向量场及解析 Jacobian。

## 2. 五个平衡点与 Hill 通道

$\Omega_z=-z[(1-\mu)/r_1^3+\mu/r_2^3]$，所以平衡点都在 $z=0$。在 $y=0$ 的 x 轴上，沿轴力为

$$
F(x)=x-(1-\mu)\frac{x+\mu}{|x+\mu|^3}-\mu\frac{x-1+\mu}{|x-1+\mu|^3},\qquad
F'(x)=1+2\frac{1-\mu}{|x+\mu|^3}+2\frac{\mu}{|x-1+\mu|^3}>0.
$$

两主星奇点把轴分成三个区间。每段都从负值变到正值，因此恰有一个根；代码逐段括根，不跨越奇点。由内到外分别检查 L1（两主星之间）、L2（小主星右侧）、L3（大主星左侧）。若 $y\ne0$，$\Omega_y=0$ 使加权逆三次距离之和为 1，再代入 $\Omega_x=0$ 得 $r_1=r_2=1$；两交点即 L4/L5：$(1/2-\mu,\pm\sqrt3/2,0)$。

链式法则给出 $\dot C_J=2v^T\nabla\Omega-2v^T(\nabla\Omega+Bv)=0$，因为 $B^T=-B$。于是

$$
C_J=2\Omega-\|v\|^2,\qquad \mathcal H_{C_J}=\{q:2\Omega(q)\ge C_J\}.
$$

Hill 允许区是固定 Jacobi 能壳在**位置空间**的投影。边界 $2\Omega=C_J$ 上速度只能为零；通道打开只表示通过成为可能，并不指定轨道方向或保证通过。`hill` 画的是 $z=0$ 切片，不是三维能壳；`potential` 的全景做了色标截断，计算用的是未截断的势。

设 $C_i=2\Omega(L_i)$。在 L1 或 L2 的平面邻域，对 $\xi=x-x_i,\eta=y$ 展开（$\Omega_{xy}=0$）：

$$
2\Omega-C_J=(C_i-C_J)+\Omega_{xx}(L_i)\xi^2+\Omega_{yy}(L_i)\eta^2+O(\|\delta q\|^3).
$$

$\Omega_{xx}>0$、$\Omega_{yy}<0$，故临界等值线局部像两条相交直线。略降 $C_J$，在 $x=x_i$ 处因 $y$ 反射对称，余项从 $O(\eta^4)$ 起，边界半宽为

$$
w_i(C_J)=\sqrt{\frac{C_i-C_J}{-\Omega_{yy}(L_i)}}\,[1+O(C_i-C_J)].
$$

实验对 $2\Omega(x_i,w_i,0)=C_J$ 直接求根，在双对数坐标上与斜率 $1/2$ 的预测对比。地月样例 $C_1\simeq3.188341$、$C_2\simeq3.172160$，所以降低 $C_J$ 时先开 L1，再开 L2。暂不把这些局部半宽当作整个能壳的通量；通量还涉及速度和过截面方向。

## 3. 线性谱与 Routh 临界比

写 $H_\Omega=\nabla^2\Omega$，则

$$
H_\Omega=\operatorname{diag}(1,1,0)+\sum_i m_i\left(\frac{3d_id_i^T}{r_i^5}-\frac{I}{r_i^3}\right),
\qquad A=Df=\begin{pmatrix}0&I\\H_\Omega&B\end{pmatrix},
$$

其中求和的 $m_i$ 是无量纲质量。在平面平衡点，竖直模态不与平面耦合。将平面位移代入 $u(t)=e^{\lambda t}u_0$，求行列式得

$$
\lambda^4+(4-\Omega_{xx}-\Omega_{yy})\lambda^2+
\Omega_{xx}\Omega_{yy}-\Omega_{xy}^2=0.
$$

共线点的常数项为负，所以两个 $\lambda^2$ 一正一负；一个实增长模态足以使平衡点线性不稳定。L4/L5 的 Hessian 元素为 $\Omega_{xx}=3/4,\Omega_{yy}=9/4,\Omega_{xy}=\pm3\sqrt3(1-2\mu)/4$，竖直方向 $\Omega_{zz}=-1$。因此平面谱满足

$$
\lambda_\pm^2=\frac{-1\pm\sqrt{1-27\mu(1-\mu)}}{2},\qquad
\mu_R=\frac{1-\sqrt{23/27}}2\simeq0.0385208965.
$$

在 $0<\mu<\mu_R$，平面有两组纯虚模态，外加竖直的 $\pm i$；地月 $\mu\simeq0.012151$ 落在该区间。在 $\mu_R$，两平面频率相遇于 $1/\sqrt2$；重复根处单看实部为零不能推出扰动有界。越过临界值，平面出现带非零实部的复四元组。`routh` 同时画解析分支和直接求 `eig(A)` 的增长率；临界点的重根比普通谱点更敏感。这个判据不是对现实地月系统或任意有限幅扰动的稳定性保证。

## 4. 半周期打靶：对称性把六个条件减成三个

记 $\varphi_t(X_0)$ 为流。反射 $\mathcal R(x,y,z,v_x,v_y,v_z)=(x,-y,z,-v_x,v_y,-v_z)$ 满足 $\mathcal R\varphi_t=\varphi_{-t}\mathcal R$。若 $X_0$ 和 $X_\tau$ 都在不动集 $\{y=v_x=v_z=0\}$ 上，则从同一中点沿反向镜像重走另一半：$\varphi_\tau(X_\tau)=\mathcal R\varphi_{-\tau}(X_\tau)=X_0$。这就是半周期条件能产生周期 $T=2\tau$ 的原因。

- **空间 Halo**：固定 $z_0$，调整初始 $x_0,v_{y0}$ 和 $\tau$，使终端 $y,v_x,v_z$ 为零。
- **平面 Lyapunov**：$z=v_z=0$ 由方程保持，固定 $x_0$，调整 $v_{y0},\tau$ 使终端 $y,v_x$ 为零。这里的 Lyapunov 指轨道族，不是混沌实验的 Lyapunov 指数。

对 $X(t)=\varphi_t(X_0)$ 求初值导数，链式法则得到状态转移矩阵（STM）：

$$
\Phi(t)=D_{X_0}\varphi_t(X_0),\qquad \dot\Phi=A(X(t))\Phi,\qquad \Phi(0)=I.
$$

`cr3bp_variational` 把六维状态与按列打包的 36 个 STM 元素一起积分。令 $U$ 插入初始自由分量、$P$ 选终端约束，Newton 更新来自

$$
g=P\varphi_\tau(X_0),\qquad
Dg=\left[P\Phi(\tau)U\quad P f(X(\tau))\right],\qquad Dg\,\Delta=-g.
$$

最后一列是改变终止时刻的导数，不能用 STM 的某一列替代。求解以 JPL 目录状态为种子，纠正后重新传播整个周期测 $\|X(T)-X(0)\|$。延拓以新 $z_0$ 为参数，每次使用前一解作初猜；$T,C_J$ 都是输出量。它不是伪弧长延拓，遇到 $z_0$ 参数化折返或分岔时不能保证越过，示例也不声称从平面支算出了 Halo 分岔点。

## 5. Floquet 乘子不是周期闭合误差

单周期矩阵 $M=\Phi(T)$ 描述小扰动转一圈的映射。若 $Mw=\rho w$，扰动经过 $k$ 圈在线性近似内乘 $\rho^k$；$\log|\rho|/T$ 是该方向的指数增长率。图中一张复平面聚焦单位圆，另一张以对数轴保留全部模长，以免大的实乘子挤掉中心结构。

旋转速度 $v$ 不是正则动量。令 $S q=\hat z\times q$，$p=v+Sq$，则旋转 Hamiltonian 为

$$
H(q,p)=\tfrac12\|p\|^2-p^TSq-\sum_i m_i/r_i=-C_J/2,
\quad
K=\begin{pmatrix}I&0\\S&I\end{pmatrix},\quad
J_v=K^T\begin{pmatrix}0&I\\-I&0\end{pmatrix}K.
$$

精确流在 $(q,v)$ 坐标保持的是 $M^T J_v M=J_v$，而不是直接用正则 $J$。实辛矩阵的乘子以互反和共轭成组；自治系统沿周期轨道的切向量 $f(X_0)$ 是单位乘子，互反结构提供第二个单位乘子（含代数重数，不保证两个独立特征向量）。数值上接近 1 的根可能轻微分裂，不能把任意分裂都解读为物理不稳定。参考 Halo 的主模长约 92.71，即使名义轨道闭合到 $10^{-14}$，附近状态也不会因此闭合。两条目录参考轨道均有实互反双曲对，用 $|\rho+1/\rho|/2$ 与它们的 JPL 稳定性指数对照；这里不把该单对公式外推为所有谱型的目录定义。

## 6. 流形、截面和独立校验

在参考周期轨道的相位 $t_i$，特征方向按 $w(t_i)=\Phi(t_i)w(0)$ 输运后归一化。取两侧的 $X(t_i)\pm\epsilon w(t_i)$：模长小于 1 的方向反向传播，模长大于 1 的方向正向传播。稳定流形的“稳定”仍指**正时间**趋近周期轨道，反向积分只是为了让邻近轨迹离开周期轨道、显出几何。精确不变流形在同一 Jacobi 能壳上；线性起步不是精确流形坐标，存在有限位移误差，所以诊断对比整条分支与 Halo 的 $C_J$，而不只检查分支自己的漂移。

两张 $x=\mathrm{const}$ 截面在参考 Halo 的 x 范围以外。分支到达任一截面就停止，保存首交时刻与全部六个状态分量；图只投影到 $(y,z)$。积分到时间上限仍未命中不等于不存在交点。截面上重合的二维点不保证速度相同，不能由图宣布同宿或异宿连接；这也不是[收集多次同向回归的庞加莱图](chaos.md)。

STM 另与不含变分方程的独立状态传播比较：取单位方向 $u$，用 $[\varphi_t(X+hu)-\varphi_t(X-hu)]/(2h)$ 逼近 $\Phi(t)u$。Taylor 展开中偶数阶项抵消，截断误差是 $O(h^2)$；单侧差分为 $O(h)$。当 $h$ 过小时，除以 $h$ 放大积分和舍入误差，故最后几级反而可能变差。闭合、Jacobi 漂移、STM 差分、辛形式和目录对照各验证不同性质，不能互相替代。

### 延伸阅读

- [NASA/JPL 三体周期轨道 API](https://ssd-api.jpl.nasa.gov/doc/periodic_orbits.html)：归一化、状态约定及数据字段。
- W. S. Koon, M. W. Lo, J. E. Marsden, S. D. Ross, *Dynamical Systems, the Three-Body Problem and Space Mission Design*：平动点附近的几何、周期轨道与输运。
- [D. L. Richardson, “Analytic construction of periodic orbits about the collinear points”](https://doi.org/10.1007/BF01229511)：由局部解析近似构造 Halo 初猜；本实验使用的是目录种子而不是这套近似。
