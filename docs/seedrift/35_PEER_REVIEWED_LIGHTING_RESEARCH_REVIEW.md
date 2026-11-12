# Peer-Reviewed Lighting Research Review and Seedrift Design Decisions

**Document state:** Literature review and proposed engineering decisions  
**Research date:** 2026-11-12  
**Implementation status:** Research only. No renderer code or benchmark results are implied.  
**Evidence policy:** Prefer peer-reviewed journals/conference proceedings and primary research. Engine manuals are used only to verify engine-specific constraints, not as scientific evidence.

## 1. Why this review exists

Earlier lighting notes relied too heavily on engine documentation and practitioner explanations. This document establishes a stronger research base from computer graphics, radiative transfer, underwater optics, tissue optics and marine bioluminescence. It separates:
- Physical laws and experimentally grounded findings.
- Peer-reviewed rendering algorithms.
- Engineering approximations suitable for real-time games.
- Seedrift-specific hypotheses requiring validation.

A Google Scholar search result is a discovery mechanism, not itself evidence quality. Each selected work is identified by its publication venue, DOI or stable publisher/repository record where available.

## 2. Literature matrix

| Research | Venue / year | Main contribution | Seedrift relevance | Limitations |
|---|---|---|---|---|
| Bruneton & Neyret, Precomputed Atmospheric Scattering | Computer Graphics Forum / Eurographics Symposium on Rendering, 2008 | Precomputed atmospheric light transport; Rayleigh and Mie multiple scattering; ground-to-space views | Foundational model for a luminous atmosphere if canon permits one | Earth-like solar assumptions need adaptation; LUT storage/precision and integration costs |
| Hillaire, A Scalable and Production Ready Sky and Atmosphere Rendering Technique | Computer Graphics Forum, 2020 | Practical atmosphere from ground to space; compact LUTs; real-time multiple-scattering approximation | Useful scalable atmosphere architecture | Assumes an illuminating source; not directly a solution for sunless Kharon |
| Tóth & Umenhoffer, Real-time Volumetric Lighting in Participating Media | Eurographics Short Papers, 2009 | GPU single-scattering light shafts with shadow maps and interleaved sampling | Local dust/fog shafts and shadowed media | Single scattering; older hardware assumptions; not a universal dense-media solution |
| Monte Carlo Methods for Volumetric Light Transport Simulation | Computer Graphics Forum, 2018 | Survey of Monte Carlo estimators, free-path sampling, transmittance and null-collision methods | Reference/ground truth path for validating approximations and heterogeneous density | Monte Carlo noise and compute cost make it unsuitable as default real-time path |
| Jensen et al., A Practical Model for Subsurface Light Transport | ACM SIGGRAPH, 2001 | BSSRDF dipole diffusion model with exact single scattering plus approximate multiple scattering | Skin, membranes, fleshy tissue, wax-like and translucent organic matter | Diffusion assumptions break for thin layers, small structures and strongly directional transport |
| Jimenez et al., Separable Subsurface Scattering | Computer Graphics Forum, 2015 | Efficient separable screen-space approximations; two 1D convolutions; reported sub-millisecond results in authors' test setup | Potential hero-organism skin/tissue effect | Published timings are hardware- and implementation-specific, not a Seedrift performance promise |
| Wang et al., State of the Art in Efficient Translucent Material Rendering with BSSRDF | Computer Graphics Forum, 2023 | Survey of BSSRDF models, precomputation and texture methods, limitations | Helps select the right tissue/material approximation | BSSRDF models are not general solutions for arbitrary participating volumes |
| Akkaynak & Treibitz, A Revised Underwater Image Formation Model | IEEE CVPR, 2018 | Direct transmission and backscatter use distinct wavelength-dependent coefficients; validated with in-situ ocean measurements | Prevents incorrect generic blue-fog underwater rendering | Image formation model is not a complete real-time underwater GI renderer |
| Zhu & Liu, Review of Monte Carlo Modeling of Light Transport in Tissues | Journal of Biomedical Optics, 2013 | Reviews photon-packet tissue transport, tissue models and acceleration methods | Scientific reference for tissue absorption/scattering/fluorescence and offline validation | Biomedical optical measurement assumptions differ from game-camera rendering |
| Duchatelet & Dupont, Marine eukaryote bioluminescence: a review of species and their functional biology | Marine Life Science & Technology, online 2024 / issue 2025 | Reviews 1,718 documented luminous marine eukaryote species; biochemical systems, wavelength, controls and proposed functions | Biological basis for organism light emission and behavior | Many ecological functions remain inferred or weakly demonstrated; avoid treating every proposed function as proven |
| Crassin et al., Interactive Indirect Illumination Using Voxel Cone Tracing | Computer Graphics Forum, 2011 | Dynamic voxel hierarchy and cone tracing for approximate indirect light | Research option for aggregate indirect lighting and color bleeding | Voxel memory, update cost, light leakage and resolution tradeoffs |
| Dynamic Voxel-Based Global Illumination | Computer Graphics Forum, 2024 | Dynamic voxel GI for a single light bounce and dynamic objects | Modern reference for evaluating voxel GI alternatives | Paper results do not establish compatibility with Godot 4.3 Compatibility or Seedrift target hardware |
| Adaptive Multi-view Radiance Caching for Heterogeneous Participating Media | Computer Graphics Forum, 2025 | World-space hierarchical radiance probes; avoids camera reprojection artifacts; handles multiple scattering | Research frontier for camera-stable dense heterogeneous volumes | Newer technique; complexity and hardware cost must be evaluated before considering implementation |

## 3. Findings: atmospheric light transport

Bruneton and Neyret (2008) demonstrate that atmospheric appearance can be computed from a precomputed representation of the light transport equation, covering Rayleigh and Mie multiple scattering, twilight, aerial perspective and ground shadows. Hillaire (2020) provides a more production-oriented approach that reduces reliance on high-dimensional lookup tables and proposes an approximation for multiple scattering.

**Engineering conclusion:** atmosphere should be a compact field/lookup computation, not millions of particles. Use physical atmosphere parameters (molecular/aerosol density, scale heights, scattering/absorption coefficients and source spectrum) to generate the visual sky and aerial perspective. Use a separate renderer path for local smoke/spores and clouds.

**Kharon canon:** the atmosphere may scatter light from local emitters, faint stars, geothermal phenomena or biological sources, but do not instantiate an Earth-like bright solar sky. If there is no strong incident source, atmospheric scattering cannot create large quantities of light from nothing. It redistributes incident radiance.

## 4. Findings: local volumetric lighting

Tóth and Umenhoffer (2009) demonstrate a real-time GPU method for single-scattering shafts using shadow maps and interleaved sampling. The 2018 Computer Graphics Forum Monte Carlo survey reviews more general stochastic light-transport estimators, including null-collision methods for spatially varying density.

The 2025 radiance-caching work challenges the assumption that camera-aligned froxels are always best: a world-space hierarchical probe grid can avoid reprojection artifacts and support multiple views, but requires a more complex cache and integration strategy.

**Engineering conclusion:** do not commit Seedrift to froxels as the only representation. Benchmark at least:
A. Camera-aligned froxel integration (bounded screen-space work, temporal reprojection risk).
B. World-space hierarchical radiance probes (stable under camera motion, cache update complexity).
C. Compatibility fallback using depth/height fog, bounded local shader volumes and representative particles.

Use a simple single-scattering path for sparse media first. Dense media may need a multiple-scattering approximation, but it should be activated only for visually important regions.

## 5. Findings: biological materials and subsurface scattering

Jensen et al. (SIGGRAPH 2001) formalized a practical BSSRDF model using a dipole diffusion approximation for multiple scattering. Later real-time work, including separable subsurface scattering (2015), shows that screen-space convolution approximations can be efficient. The 2023 survey emphasizes that BSSRDF methods rely on assumptions about object geometry and light distribution; they are not universal volume transport solvers.

**Engineering conclusion:** assign optical models by scale and material:
- Hero translucent organism: BSSRDF/screen-space SSS where supported.
- Thin membrane: thickness-aware transmission or a controlled approximation; diffusion may fail.
- Distant organism: ordinary PBR plus backlighting/wrap approximation.
- Dense tissue or cell colony: aggregate volume/density field.
- Individual microscopic cell: simplified material unless inspection mode justifies extra cost.

Never apply SSS to every organism instance by default. A shared material shader with per-instance parameters and LOD-controlled variants is more scalable.

## 6. Findings: underwater image formation

Akkaynak and Treibitz (CVPR 2018) show that underwater direct transmission and backscatter cannot safely be represented by the same attenuation coefficients. Their revised model is grounded in oceanographic measurements and in-situ validation.

**Engineering conclusion:** underwater rendering needs separate terms for:
- Direct object radiance attenuated along the camera path.
- Forward-scattered light that blurs image detail.
- Backscatter between camera and object.
- Wavelength-dependent attenuation.
- Local illumination geometry, especially in dark water.

A single blue distance fog is an artistic fallback, not a physically grounded underwater model. Kharon's water optical coefficients must be defined from its fictional composition and tuned against a documented reference palette. A physically plausible rendering can still be artistically adjusted, but overrides must be explicit.

## 7. Findings: bioluminescence as biology, not just bloom

Duchatelet and Dupont's 2024/2025 review compiles 1,718 documented marine eukaryote species and reports information on emission color/wavelength, intrinsic versus symbiotic light production, biochemical systems, photogenic structures, physiological controls and proposed ecological functions. The authors also caution that many ecological functions are inferred rather than directly demonstrated.

**Engineering conclusion:** Seedrift should model the light-producing organism with separate data for:
- Emission spectrum or simplified spectral bands.
- Intensity/output rate.
- Trigger and control state.
- Intrinsic or symbiotic mechanism.
- Energy/substrate cost.
- Emission duration and duty cycle.
- Biological function confidence (observed, experimentally supported, inferred, fictional).

The renderer then maps emission into HDR radiance. Bloom only creates a camera-space halo; it does not illuminate the environment. Real illumination must come from a selected local light or a low-frequency aggregate irradiance approximation.

## 8. Findings: tissue optics and offline validation

Zhu and Liu (2013) review Monte Carlo light transport in biological tissue, including photon-packet interactions, absorption, scattering, fluorescence and acceleration methods. This suggests a useful development workflow: use offline Monte Carlo or a simpler numerical reference to validate the behavior of Seedrift's simplified tissue shader, but do not run photon Monte Carlo for every game frame.

For a simplified homogeneous slab, compare:
- Transmittance as thickness increases.
- Reflected/backscattered energy.
- Wavelength-dependent color change.
- Fluorescence emission energy and spectrum.
- Conservation bounds for reflected, absorbed and transmitted fractions.

The game shader is a visual approximation. The offline model is a validation instrument, not the production runtime.

## 9. Research-to-implementation decisions

| Feature | Candidate model | Runtime tier | Initial recommendation |
|---|---|---|---|
| Global atmosphere | Bruneton/Hillaire-style LUT or compact analytic model | Global | Prototype only if canon and source illumination justify it |
| Local dust/spores | Single-scattering volume + instanced motes | Local | Start with low-cost bounded volumes |
| Dense plume/cloud | Density field + approximate multiple scattering | Local/region | Hero areas only; benchmark |
| Underwater | Akkaynak–Treibitz-inspired direct/backscatter separation | Camera/region | Build a dedicated underwater shader prototype |
| Hero skin/tissue | Separable SSS/BSSRDF approximation | Near-camera | Optional hero material variant |
| Distant organisms | PBR + backlight approximation | Mid/far | Default scalable representation |
| Bioluminescence | HDR emission + selected local lights + aggregate field | All scales | Never one light per emitter |
| Indirect light | Environment/probes/optional voxel GI | Region | Evaluate only after renderer benchmark |
| Offline reference | Monte Carlo or numerical transport test | Development only | Use to validate selected materials/volumes |

## 10. Evidence and uncertainty register

- **High confidence:** inverse-square illumination, Beer–Lambert transmittance, wavelength-dependent underwater attenuation, and the distinction between emission and reflected illumination.
- **High confidence:** BSSRDF/subsurface scattering is appropriate for some optically thick translucent materials but has model assumptions and is not a universal volume solver.
- **Research-supported, implementation-dependent:** froxel integration, world-space radiance caching, voxel GI and separable SSS can be useful real-time methods, but actual performance depends on resolution, hardware, implementation and scene.
- **Biological evidence with caveats:** marine bioluminescence is widespread and diverse, but ecological function is not established for every species or emission behavior.
- **Unknown for Seedrift:** actual cost on the target hardware, best Compatibility volume strategy, ideal optical parameters for Kharon's media, and whether a renderer change is justified.

## 11. Proposed validation work

1. Build a CPU reference for homogeneous and heterogeneous transmittance.
2. Build a small offline numerical/Monte Carlo reference for a few tissue and medium profiles.
3. Build isolated Godot scenes for sparse dust, dense spores, underwater backscatter, translucent tissue and bioluminescent colonies.
4. Compare Compatibility shader-volume and Forward+ volumetric variants only on devices that support them.
5. Capture fixed camera paths, fixed seeds and fixed exposure.
6. Record p50/p95/p99 GPU and CPU frame times, memory, overdraw proxy, volume resolution and artifact notes.
7. Do not publish minimum specifications until tests are run on named hardware.

## 12. Primary research references

1. Bruneton, E. & Neyret, F. (2008). *Precomputed Atmospheric Scattering*. Computer Graphics Forum 27(4). DOI: https://doi.org/10.1111/j.1467-8659.2008.01245.x
2. Hillaire, S. (2020). *A Scalable and Production Ready Sky and Atmosphere Rendering Technique*. Computer Graphics Forum 39(4), 13–22. DOI: https://doi.org/10.1111/cgf.14050
3. Tóth, B. & Umenhoffer, T. (2009). *Real-time Volumetric Lighting in Participating Media*. Eurographics 2009 Short Papers. DOI: https://doi.org/10.2312/egs.20091048
4. *Monte Carlo Methods for Volumetric Light Transport Simulation* (2018). Computer Graphics Forum. DOI: https://doi.org/10.1111/cgf.13383
5. Jensen, H. W., Marschner, S. R., Levoy, M. & Hanrahan, P. (2001). *A Practical Model for Subsurface Light Transport*. ACM SIGGRAPH. https://graphics.stanford.edu/papers/bssrdf/
6. Jimenez, J. et al. (2015). *Separable Subsurface Scattering*. Computer Graphics Forum. DOI: https://doi.org/10.1111/cgf.12529
7. Wang, L. et al. (2023). *State of the Art in Efficient Translucent Material Rendering with BSSRDF*. Computer Graphics Forum. DOI: https://doi.org/10.1111/cgf.14998
8. Akkaynak, D. & Treibitz, T. (2018). *A Revised Underwater Image Formation Model*. IEEE CVPR, 6723–6732. DOI: https://doi.org/10.1109/CVPR.2018.00703
9. Zhu, C. & Liu, Q. (2013). *Review of Monte Carlo modeling of light transport in tissues*. Journal of Biomedical Optics 18(5), 050902. DOI: https://doi.org/10.1117/1.JBO.18.5.050902
10. Duchatelet, L. & Dupont, S. (2024 online; 2025 issue). *Marine eukaryote bioluminescence: a review of species and their functional biology*. Marine Life Science & Technology 7, 366–381. DOI: https://doi.org/10.1007/s42995-024-00250-0
11. Crassin, C. et al. (2011). *Interactive Indirect Illumination Using Voxel Cone Tracing*. Computer Graphics Forum 30(7). DOI: https://doi.org/10.1111/j.1467-8659.2011.02063.x
12. *Dynamic Voxel-Based Global Illumination* (2024). Computer Graphics Forum 44(1). DOI: https://doi.org/10.1111/cgf.15262
13. *Adaptive Multi-view Radiance Caching for Heterogeneous Participating Media* (2025). Computer Graphics Forum. DOI: https://doi.org/10.1111/cgf.70051

## 13. Discovery and verification links

- Google Scholar query — volumetric light transport: https://scholar.google.com/scholar?q=volumetric+light+transport+participating+media+real-time+rendering
- Google Scholar query — subsurface scattering: https://scholar.google.com/scholar?q=real-time+subsurface+scattering+BSSRDF+rendering
- Google Scholar query — underwater image formation: https://scholar.google.com/scholar?q=underwater+image+formation+model+attenuation+backscatter
- Google Scholar query — biological bioluminescence: https://scholar.google.com/scholar?q=marine+bioluminescence+functional+biology+review
- Eurographics Digital Library — Bruneton & Neyret: https://diglib.eg.org/items/0af15b7c-795a-4cca-97d3-4cc9b99126e4
- Eurographics Digital Library — Tóth & Umenhoffer: https://diglib.eg.org/items/07d33179-3056-49d8-b404-c13be46c8baf
- PubMed — tissue Monte Carlo review: https://pubmed.ncbi.nlm.nih.gov/23698318/
- PubMed — marine bioluminescence review: https://pubmed.ncbi.nlm.nih.gov/40417256/
- CVF Open Access — underwater model: https://openaccess.thecvf.com/content_cvpr_2018/html/Akkaynak_A_Revised_Underwater_CVPR_2018_paper.html


## 14.1. Additional peer-reviewed sources and scope corrections

The earlier literature matrix is supplemented by primary publisher/PubMed records checked during this review. These references support the specific claims about cell optical properties, tissue absorption/scattering, plant light-harvesting structures and the distinction between direct underwater transmission and backscatter.

- Jacques, S.L. (2013), *Optical properties of biological tissues: a review*, Physics in Medicine & Biology 58(11), R37–R61. https://doi.org/10.1088/0031-9155/58/11/R37
- Gul, B. et al. (2021), *Cell refractive index: Models, insights, applications and future perspectives*, Photodiagnosis and Photodynamic Therapy 33, 102096. https://doi.org/10.1016/j.pdpdt.2020.102096
- Iwai, M., Patel-Tupper, D. & Niyogi, K.K. (2024), *Structural Diversity in Eukaryotic Photosynthetic Light Harvesting*, Annual Review of Plant Biology 75, 119–152. https://doi.org/10.1146/annurev-arplant-070623-015519
- Akkaynak, D. & Treibitz, T. (2018), *A Revised Underwater Image Formation Model*, IEEE CVPR. https://doi.org/10.1109/CVPR.2018.00703
- Stadlbauer, P. et al. (2025), *Adaptive Multi-view Radiance Caching for Heterogeneous Participating Media*, Computer Graphics Forum 44(2), e70051. https://doi.org/10.1111/cgf.70051
- Cosin Ayerbe, A., Poulin, P. & Patow, G. (2025), *Dynamic Voxel-Based Global Illumination*, Computer Graphics Forum 44(1), e15262. https://doi.org/10.1111/cgf.15262

**Scope correction:** the photosynthetic light-harvesting review is relevant to organisms that actually use photosynthesis. It does not imply that Kharon's native ecosystems are solar-powered. Kharon's energy pathways remain constrained by its established sunless-rogue-planet canon.
