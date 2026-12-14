# NIST Lennard-Jones reference fixture

nist_lj_sample_config_periodic4.xyz is the 30-particle cubic-cell configuration 4 distributed with the NIST-maintained FEASST project.

- Source configuration: https://github.com/usnistgov/feasst/blob/main/plugin/configuration/test/data/lj_sample_config_periodic4.xyz
- NIST cuboid-cell reference calculations: https://www.nist.gov/mml/csd/chemical-informatics-group/lennard-jones-fluid-reference-calculations-cuboid-cell

For configuration 4 with the unshifted Lennard-Jones potential truncated at rc*=3 and standard homogeneous-fluid tail correction, the NIST table reports rounded values U_pair*=-16.790, W_pair*=-46.249, and total U_LRC*=-0.54517. The test checks pair energy, cached and direct pair virials, the virial as a finite-difference derivative under uniform dilation, and the analytic tail-energy correction. The energy and tail expectations use higher precision retained in the NIST-maintained FEASST regression example; the virial threshold respects the precision published in the NIST table.

This fixture validates one deterministic configuration and local pair-kernel accounting. It does not validate an NVE trajectory, equilibration, phase identity, production statistics, or the high-density pressure comparison at rho*=0.900. Those remain separate scientific checks.
