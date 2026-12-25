# 数据来源与致谢 · Data credits

[中文导读](README.md) · [English guide](README.en.md) · [复算与表格索引 · Reproduction](DATA.md)

两组观测都来自 SDSS-III BOSS DR12。使用的是研究者公开的统计产品。我们没有重新处理星系光谱。文中的拟合、误差诊断和自定的三角形加权量由本篇计算。九点模型的读数完全由程序生成。

Both observational analyses use SDSS-III BOSS DR12 public summary products. We did not reduce galaxy spectra. The refits, uncertainty diagnostics and triangle contrasts were computed for this note. All nine-site observations are simulated.

## 星系、模拟与功率谱 · Galaxies, mocks and power spectra

- [Alam et al. (2015), SDSS Data Releases 11 and 12](https://arxiv.org/abs/1501.00963) and [Reid et al. (2016), BOSS DR12 target selection and large-scale structure catalogues](https://arxiv.org/abs/1509.06529) describe the survey and galaxy sample.
- [Kitaura et al. (2016), galaxy mocks for the final BOSS release](https://arxiv.org/abs/1509.06400) describe the MultiDark-Patchy catalogues. They model survey scatter. Each mock is a simulation, not a second observed sky.
- [Beutler, Castorina and Zhang (2019)](https://arxiv.org/abs/1810.05051) give the wide-angle treatment. [Beutler and McDonald (2021), Table 1](https://arxiv.org/pdf/2106.06324#page=17) gives cap counts, redshift ranges and mock counts. [Appendix A](https://arxiv.org/pdf/2106.06324#page=31) documents the supplied products.
- The [data hub](https://fbeutler.github.io/hub/deconv_paper.html) provides measured spectra, survey window, wide-angle matrix and pre-reconstruction covariance for each cap. We checked the mode-weighted binning against the authors’ [reader](https://github.com/fbeutler/pk_tools/blob/master/pk_tools.py#L16-L87). The [manifest](inputs/manifest.csv) identifies all 16 files by name, byte count and SHA-256. Prepend `https://fbeutler.github.io/hub/` to the file column. [Our reader](survey_input.py) loads numerical files only.
- [CAMB](https://arxiv.org/abs/astro-ph/9911177) supplies the optional reference shape. Its [results interface](https://camb.readthedocs.io/en/latest/results.html) specifies the matter-power and amplitude calls. [Our script](spectrum.py) produces [the settings and normalisation](inputs/template.csv) and [the unit-amplitude spectrum](inputs/shape.csv). These are model products.

功率谱采用上列数据发布页的测量列，按模式数合并细格。矩阵处理保留理论端的全部 400 格和三个偶多极矩。模拟目录用于估计协方差。我们自行产生的高斯重拟合样本另有标记。参考谱单独由 CAMB 计算，未将其当作巡天实测值。

## 三角形 · Bispectrum

- [Philcox (2021), cubic estimators](https://arxiv.org/abs/2107.06287) and [Ivanov et al., §6.3 and Figure 1](https://arxiv.org/pdf/2302.04414#page=19) describe the estimator and BOSS application. See also the [earlier joint power and bispectrum analysis by Gil-Marín et al.](https://arxiv.org/abs/1606.00439).
- Source archive maintained by Oliver Philcox and collaborators, [Spectra-Without-Windows, pinned revision](https://github.com/oliverphilcox/Spectra-Without-Windows/tree/f42142b0c36bddc96ae270457016451e0429c0d4/bk). We use the [four BOSS files](https://github.com/oliverphilcox/Spectra-Without-Windows/tree/f42142b0c36bddc96ae270457016451e0429c0d4/bk/data/boss) and [2,048 Patchy files per region](https://github.com/oliverphilcox/Spectra-Without-Windows/tree/f42142b0c36bddc96ae270457016451e0429c0d4/bk/data/patchy). Only the first four columns enter. The author’s estimator code is neither bundled nor run.
- [Our reader](tri_input.py) streams the archive and verifies a [digest for each region](inputs/triangle_source.csv). The checked table [triangles.csv](inputs/triangles.csv) contains the sorted wavenumbers and monopole in units of $10^9(\mathrm{Mpc}/h)^6$. [triangles.npz](inputs/triangles.npz) contains the same observations and half-sample means and covariances.

这份产品已在估计阶段处理窗口。本篇没有再乘功率谱那套窗口矩阵。每一半模拟目录轮流承担定权和估计散布的任务。文中的单边函数检验由本篇定义。没有采用原论文的完整似然，也没有把这批三角形与同一批星系的功率谱简单合并。

## SDSS-III

感谢提供数据和模拟的合作团队、资助机构与参与单位。以下列出 SDSS-III 的资助和管理关系及参与机构，完整官方说明见 [SDSS-III acknowledgement](https://www.sdss3.org/collaboration/boiler-plate.php)。

We acknowledge the [SDSS-III project](https://www.sdss3.org/), the scientists who produced the observations and mocks, and the teams making these measurements available. SDSS-III received support from the participating institutions, the U.S. Department of Energy Office of Science, the National Science Foundation and the Alfred P. Sloan Foundation. Management for the collaboration was provided by the Astrophysical Research Consortium.

The [official acknowledgement](https://www.sdss3.org/collaboration/boiler-plate.php) identifies these participants.

| Group | Institutions |
| --- | --- |
| Participation groups | Brazilian Participation Group, French Participation Group, German Participation Group, Michigan State/Notre Dame/JINA Participation Group, Spanish Participation Group |
| Laboratories and institutes | Brookhaven National Laboratory, Instituto de Astrofísica de Canarias, Lawrence Berkeley National Laboratory, Max Planck Institute for Astrophysics, Max Planck Institute for Extraterrestrial Physics |
| Universities | Carnegie Mellon University, Harvard University, Johns Hopkins University, New Mexico State University, New York University, Ohio State University, Pennsylvania State University, Princeton University, University of Arizona, University of Florida, University of Portsmouth, University of Tokyo, University of Utah, University of Virginia, University of Washington, Vanderbilt University, Yale University |

这些作者与机构提供了研究基础。本篇的简化拟合、解释及可能的错误由本篇自行承担。No endorsement by the data providers is implied.
