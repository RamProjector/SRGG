# ISOVYRA — AME2026/NUBASE2026 Mass Data, Q-Values, and Uncertainty Research

**Review date:** 2026-12-13  
**Status:** Research plus implemented Rust foundations: AME2026 mass-table, reaction-table, and covariance parsers; selected covariance-block extraction; NUBASE2026 evaluated-state/half-life parser; and neutral-atomic decay/separation-energy kernels. Complete decay-mode interpretation, full evaluated-data integration, and general Q-value uncertainty remain open.  
**Scope:** Establish the current evaluated nuclear-mass sources, mass-convention rules, decay/reaction energy equations, uncertainty propagation, and implementation acceptance tests.

## 1. Why this is the next nuclear-laboratory dependency

The radioactive-decay network operator now assembles constant-rate expected-population derivatives, but it cannot determine whether a proposed decay branch is energetically allowed. That requires evaluated masses, excitation energies, reaction Q-values, and uncertainty-aware thresholds.

The next laboratory layer must therefore connect nuclear-state identity and decay schemes to versioned mass data without mixing atomic and bare-nuclear conventions. It must not silently treat extrapolated masses as measured values or treat missing covariance as zero correlation.

## 2. Current evaluated data releases

### AME2026 — atomic masses and reaction energies

Argonne National Laboratory's Atomic Mass Data Resources page lists **AME2026** and its official data files, associated with *Chinese Physics C*, volume 50 (2026), articles 120002 and 120003. The publisher's article pages currently show **Available Online: 2026-12-15**, which is two days after this research review date (2026-12-13). The files are listed on the official AME/AMDC pages now, but the publication-date discrepancy must remain explicit: pin the data as an official early-release/announced snapshot and refresh the citation metadata after the publisher's stated online date. Do not backdate the journal publication.

- `mass_1.mas26`: full atomic-mass table, including mass excess, binding energy per nucleon, beta-decay energy, and atomic mass.
- `massround.mas26`: rounded atomic-mass table.
- `rct1.mas26` and `rct2.mas26`: selected reaction/separation/decay energies.
- `covariance.mas26`: variances and covariances for primary nuclides (distributed as a ZIP file).

Use the full-precision `mass_1.mas26` for calculations. Treat `massround.mas26` as a display/rounded derivative, not a primary computational input. The reaction-energy tables are valuable independent comparison data, not a replacement for the underlying mass records.

The AME distribution page explicitly instructs users to cite the original AME papers rather than citing only the electronic data files:

- AME2026 Part I, *Chinese Physics C* 50, 120002 (2026), DOI: https://doi.org/10.1088/1674-1137/aebcec (publisher page lists online availability 2026-12-15)
- AME2026 Part II, *Chinese Physics C* 50, 120003 (2026), DOI: https://doi.org/10.1088/1674-1137/aebceb (publisher page lists online availability 2026-12-15)

Official data and publication index: https://www.anl.gov/phy/atomic-mass-data-resources
- AME2026 covariance archive: https://www.anl.gov/sites/www/files/2026-11/covariance.mas26.zip

### NUBASE2026 — state properties and decay data

The Atomic Mass Data Center and Argonne list **NUBASE2026** and the machine-readable `nubase.mas26` table, associated with *Chinese Physics C* 50, 120001 (2026), DOI: https://doi.org/10.1088/1674-1137/aebced. The publisher article page likewise lists **Available Online: 2026-12-15**, after this review date. Treat the official AMDC file as a pre-publication/early-release snapshot on 2026-12-13 and refresh the citation metadata once the publisher's stated online date has passed.

NUBASE provides evaluated ground-state and isomeric-state properties including mass excess, isomer excitation energy, half-life, spin/parity, decay modes, intensities, and bibliographic references. Its 2026 evaluation describes 3,725 ground-state nuclides and 2,436 excited isomeric states in its coverage. The evaluation also includes estimates for unobserved nuclides derived from systematic trends in neighboring nuclei. Such estimates must retain their evaluation/status flags and must never be represented as direct experimental measurements.

For isomers, NUBASE generally obtains the isomeric mass excess by adding the excitation energy to the ground-state mass excess, with documented exceptions where an isomer mass helps determine the ground-state value. Therefore, the data model must preserve the evaluated state identity and the provenance of both mass and excitation energy; it must not assume every isomer mass is a wholly independent measurement.

Official NUBASE page and data: https://amdc.impcas.ac.cn/web/nubase_en.html

### Release pinning

Pin AME2026 and NUBASE2026 as distinct, versioned source releases, but preserve the 2026-12-13 early-release status and the publisher's 2026-12-15 online date in provenance. Preserve:
- original paper DOI and citation;
- exact downloaded filename and release version;
- file checksum and retrieval date;
- parser/schema version;
- original row/state identifier;
- measured/evaluated/extrapolated status;
- quoted uncertainty and any covariance availability;
- mass convention and units.

Do not overwrite older AME/NUBASE records. A simulation run must be able to identify the exact evaluation used.

## 2.1. Observed source-file formats and evaluation markers

The downloaded AME2026 mass table is exposed by Argonne as `mass_1.mas26.txt`; its internal file header identifies the table as `mass.mas26`. Preserve both the download filename and the internal table identifier. The file header gives the fixed-width Fortran layout:

`a1,i3,i5,i5,i5,1x,a3,a4,1x,f14.6,f12.6,f13.5,1x,f10.5,1x,a2,f13.5,f11.5,1x,i3,1x,f13.6,f12.6`

It explicitly warns that the format differs from AME2016 and that additional digits were added to binding-energy, beta-decay-energy, and atomic-mass fields. In the final atomic-mass fields, the integer part is a separate `i3` field, followed by the fractional atomic mass in micro-u and its uncertainty in micro-u. Convert only after parsing the integer and fractional parts independently:

\[
M_a/u = A_{\mathrm{integer}} + \frac{m_{\mathrm{fraction}}(\mu u)}{10^6}.
\]

The table marks estimated (non-experimental) values with `#` and quantities that cannot be calculated with `*`. These markers must become typed status/missing-value states; they must not be silently stripped and treated as ordinary measured numbers.

Official file: https://www.anl.gov/sites/www/files/2026-12/mass_1.mas26.txt

NUBASE2026 is also fixed-width and documents the field map at the top of `nubase.mas26`. The state code is not merely a ground/isomer boolean: the numeric state index distinguishes ground states, isomers, levels, resonances, and isobaric analogue states; the accompanying state character further qualifies some entries. The importer must preserve the raw state code and map only well-understood codes into the current `NuclearStateId` type. Additional state classes require an explicit schema extension, not lossy coercion.

NUBASE field semantics include:
- mass excess and uncertainty in keV;
- isomer excitation energy and uncertainty in keV;
- origin code for excitation energy;
- separate flags for uncertain ground/isomer ordering and reversed isomer ordering;
- half-life, unit, and uncertainty, including the literal `stbl` stable marker;
- spin/parity and isospin annotations;
- decay modes and branching intensities.

The file explicitly marks values estimated from the trend in mass surface (TMS) or neighboring-nuclei systematics (TNN). Its header notes that some final branch intensities are inferred as the remainder to 100%. The published NUBASE2026 paper adds a broader ASCII-versus-printed-table caveat: for nuclides with multiple decay modes, branches shown as unobserved (`?`) or not directly measured (`=?`) in the printed table can be represented in the ASCII file after the primary decay branches have been normalized to 100%. Therefore a numeric ASCII intensity is not, by itself, proof that the branch was directly measured. The paper also states that listed percentages are expressed per 100 decays of the parent nuclide, not relative to a primary branch; partial branch probabilities are converted to absolute parent-decay intensities where possible. Preserve the raw ASCII token and evaluation provenance, and do not infer direct measurement, reconstruct missing modes, or silently renormalize a partial set from the flat file alone.

Official file: https://www.anl.gov/sites/www/files/2026-11/nubase.mas26.txt

Primary evaluation: F.G. Kondev et al., *The NUBASE2026 Evaluation of Fundamental Nuclear Physics Properties*, Chinese Physics C 50 (2026) 120001, DOI: https://doi.org/10.1088/1674-1137/aebced. See Section 2.7 for the ASCII dissemination caveat and Section 2.5 for parent-decay normalization.

The covariance archive is a separate ZIP resource; it must be pinned and parsed independently. Do not infer covariance coverage from the presence of an uncertainty value in the mass table.

## 3. Atomic mass is not bare nuclear mass

AME reports **neutral atomic masses**. A neutral atom contains the nucleus and its bound electrons, less the total electronic binding energy. In energy units:

\[
M_{\mathrm{atom}}c^2
=
M_{\mathrm{nucleus}}c^2
+
Z m_e c^2
-
B_e(Z),
\]

so

\[
M_{\mathrm{nucleus}}
=
M_{\mathrm{atom}}
-
Z m_e
+
\frac{B_e(Z)}{c^2},
\]

where \(B_e(Z)\) is the positive total electronic binding energy.

Consequences:
- Never substitute an atomic mass where a bare nuclear mass is required without the electron-mass and electronic-binding correction.
- Never mix neutral atomic masses, ionic masses, and bare nuclear masses in one Q-value sum.
- In a highly ionized plasma, neutral-atom tabulations are not automatically the correct mass-energy inputs. Charge state and electronic environment can change electron-capture rates and atomic contributions.
- The current first Q-value implementation should prefer formula-specific neutral-atomic-mass relations whose electron bookkeeping is established, rather than expose an unsafe unrestricted generic mass-sum API.

## 4. Q-value relations using neutral atomic masses

Let \(M_a(Z,A)\) denote the neutral atomic mass, \(m_e\) the electron mass, \(M_a(^4\mathrm{He})\) the neutral helium-4 atomic mass, \(m_n\) the neutron mass, and \(M_a(^1\mathrm{H})\) the neutral hydrogen atomic mass.

For the standard neutral-atom convention, the following relations are used:

### Beta-minus decay

\[
Q_{\beta^-}
=
\left[M_a(Z,A)-M_a(Z+1,A)\right]c^2.
\]

### Beta-plus decay

\[
Q_{\beta^+}
=
\left[M_a(Z,A)-M_a(Z-1,A)-2m_e\right]c^2.
\]

The two-electron-mass term is essential when using neutral atomic masses. Omitting it produces a systematic error of approximately 1.022 MeV.

### Electron capture

\[
Q_{\mathrm{EC}}
=
\left[M_a(Z,A)-M_a(Z-1,A)\right]c^2.
\]

This is the total available atomic-mass difference. The emitted neutrino energy for a specific capture shell also depends on daughter atomic excitation/rearrangement, shell binding, nuclear recoil, and the populated final nuclear level. The Q-value alone is not a complete electron-capture spectrum model.

### Alpha decay

\[
Q_{\alpha}
=
\left[M_a(Z,A)-M_a(Z-2,A-4)-M_a(^4\mathrm{He})\right]c^2.
\]

Using neutral helium-4 is consistent with the neutral-atom electron count in this relation. Do not substitute a bare alpha-particle mass without changing the mass convention and electron accounting.

### Neutron separation energy

\[
S_n(Z,A)
=
\left[M_a(Z,A-1)+m_n-M_a(Z,A)\right]c^2.
\]

### Proton separation energy

\[
S_p(Z,A)
=
\left[M_a(Z-1,A-1)+M_a(^1\mathrm{H})-M_a(Z,A)\right]c^2.
\]

These formula-specific relations should be tested against the corresponding AME2026 reaction-energy tables. General reaction Q-values require a typed, convention-consistent inventory of all initial and final participants, including free electrons/positrons and atomic/ionic states where applicable.

## 5. Isomer excitation and Q-value thresholds

For a nuclear isomer with excitation energy \(E_x\), the nuclear-state mass-energy differs from its ground state by \(E_x\). A transition Q-value must use the actual parent and daughter nuclear states, not merely their nuclide (Z,N) identities.

For an isomer-to-ground gamma transition, the available energy is approximately the parent-daughter state mass difference, with recoil and any internal-conversion/atomic effects handled according to the selected channel. For beta-delayed particle emission, the relevant daughter excitation and particle separation thresholds must be included before declaring a channel energetically open.

The first implementation should:
- key every mass/energy record by the full `NuclearState` identity;
- keep ground-state mass excess and isomer excitation energy as distinct provenance-bearing values;
- propagate their uncertainty and correlation when known;
- reject a Q-value request if a required state or correction is missing;
- never infer a missing excitation energy as zero.

## 6. Uncertainty and covariance

If a Q-value is a linear combination of mass values, write it as

\[
Q = K\,\mathbf{a}^{T}\mathbf{m},
\qquad
K = 931.49410372(29)\;\mathrm{MeV}/u,
\]

where \(\mathbf{m}\) is a vector of masses in unified atomic mass units and \(\mathbf{a}\) contains the signed stoichiometric coefficients and any explicit electron-mass terms.

With covariance matrix \(C\) in \(u^2\),

\[
\sigma_Q^2 = K^2\,\mathbf{a}^{T}C\mathbf{a}.
\]

If only diagonal variances are used, the calculation is an independent-input approximation and must be labeled as such. AME2026 distributes a covariance file for primary nuclides; use it where the required covariance entries exist. Do not silently set unavailable off-diagonal covariance to zero and call the resulting uncertainty complete. The result should carry a completeness status such as:
- full covariance propagated;
- diagonal-only approximation;
- partial covariance coverage;
- uncertainty unavailable.

Mass excess and isomer excitation-energy uncertainties may be correlated through the evaluation procedure. Preserve the published uncertainty relationships and avoid double-counting shared ground-state uncertainty when forming an isomer mass.

## 7. Proposed Rust laboratory API boundary

The next implementation should separate:
1. `EvaluatedMassRecord`: state identity, mass convention, value, uncertainty, evaluation version, source record, and status flags.
2. `MassCovariance`: covariance entries with explicit coverage/provenance.
3. `QValueRequest`: a supported reaction/channel type with a declared mass convention and electron/atomic-state assumptions.
4. `QValueResult`: signed Q-value, unit, uncertainty, uncertainty-completeness status, and contributing source records.
5. A parser for pinned AME2026/NUBASE2026 files, validated against documented record counts, field widths, sentinels, and checksums.

Avoid a generic `sum(initial masses)-sum(final masses)` API until it can prove that the input mass convention and electron bookkeeping are compatible. Missing or extrapolated inputs must remain visible in the result.

## 8. Verification and validation ladder

1. **Parser tests:** known AME2026/NUBASE2026 records, exact source identifiers, field-width handling, missing-value sentinels, and estimated-data flags.
2. **Mass-convention tests:** atomic-to-nuclear conversion, electron count, electronic binding correction, and rejection of mixed conventions.
3. **Formula tests:** beta-minus, beta-plus (including the 2m_e term), electron capture, alpha decay, neutron separation, and proton separation.
4. **Independent comparison:** compare supported Q-values and separation energies against AME2026 `rct1.mas26` and `rct2.mas26`, accounting for their rounding and stated uncertainty.
5. **Covariance tests:** correlated two-mass difference, shared-input cancellation, partial covariance coverage, and uncertainty-completeness flags.
6. **Isomer tests:** ground/isomer identity, excitation-energy addition, transition Q-values, and correlated uncertainty.
7. **Failure tests:** missing masses, extrapolated values used without permission, invalid uncertainties, incompatible conventions, and absent atomic corrections.
8. **Reproducibility:** pinned source checksums, parser version, and stable serialization of mass provenance.

A positive Q-value is an energy-availability condition, not a decay-rate prediction. It does not establish that a transition is allowed by angular momentum/parity rules, that it has a measurable rate, or that it will dominate competing branches.

## 9. Initial Rust Q-value kernels — implemented 2026-12-13

The Rust core now contains `engine/crates/seedrift-core/src/mass.rs` with provenance-bearing `MassRecord` values and explicit mass conventions (`NeutralAtom`, `BareNucleus`, `FreeParticle`). Each record retains its evaluation family and whether the value is evaluated, extrapolated, or user-supplied.

Implemented neutral-atomic-mass central-value functions:
- beta-minus Q value;
- beta-plus Q value, including the required `2 m_e c^2` correction;
- electron-capture Q value, without the beta-plus correction.

The functions validate the required parent/daughter (Z,A) relationship and reject non-neutral-atomic mass conventions. They accept an explicit parent/daughter covariance in `u^2`. If either mass uncertainty or covariance is missing, the central Q value remains available but no uncertainty is reported; the implementation does not assume independence or silently set covariance to zero. The returned uncertainty is mass-covariance-only: CODATA conversion-constant uncertainties, shell-specific electron-capture neutrino energies, recoil, and atomic rearrangement are not yet propagated.

The Q-value kernels retain a flag when an input is extrapolated. They do not import AME/NUBASE files, perform atomic-to-nuclear conversion, calculate alpha/separation energies, or supply full covariance matrices.

**Verification:** Rust Core workflow run `49094987149` passed on source commit `a9a85fc79eb8469940f9a70410c9c701096edb00`: formatting passed, workspace tests passed (96 passed, 0 failed), and Clippy passed with warnings denied.

## 10. AME2026 fixed-width atomic-mass parser — implemented 2026-12-13

The Rust core now includes `engine/crates/seedrift-core/src/ame2026.rs`, a version-specific parser for the official AME2026 `mass_1.mas26.txt` fixed-width distribution.

The parser:
- reads the documented AME2026 fixed-width fields rather than splitting on whitespace;
- validates the neutron number, proton number, and mass number identity;
- reconstructs atomic mass from the separate integer-u and fractional-micro-u fields;
- converts the quoted atomic-mass uncertainty from micro-u to u;
- preserves element symbol and original source line number;
- labels rows containing the AME `#` estimate marker as extrapolated estimates;
- treats `*`/missing mass values as unavailable rather than converting them to zero;
- pins parsed records to `MassEvaluation::Ame2026` and `MassConvention::NeutralAtom`.

The parser is intentionally AME2026-specific because the source header warns that field widths differ from earlier AME formats. It does not parse the NUBASE2026 state table, covariance ZIP, mass-excess/binding-energy auxiliary columns, or older AME releases. It does not mirror the full official data file into the repository; the source URL and format are recorded above.

**Verification:** Rust Core workflow run `49095355593` passed on source commit `d0ed0b6027ba480eaf499d18b05d8478ed528198`: formatting passed, 99 workspace tests passed, and Clippy passed with warnings denied. Parser tests include official-format neutron and carbon-12 rows, an estimate-marker fixture, inconsistent nuclide identity, and missing atomic mass.

## 11. NUBASE2026 evaluated-state parser — implemented 2026-12-13

The Rust core now includes `engine/crates/seedrift-core/src/nubase2026.rs`, a fixed-width parser for the official `nubase.mas26.txt` data layout. The nuclear-state identity model was extended with `NuclearStateId::Evaluated { index, symbol }` so raw evaluated state codes can be preserved without forcing every state into a ground/isomer classification.

The parser preserves:
- nuclide (A,Z) identity and NUBASE state index/symbol;
- explicit `m/n` isomer codes, while ambiguous `p/q/r/x` and IAS/resonance/level codes remain raw evaluated identities;
- mass excess, mass uncertainty, excitation energy and excitation uncertainty in keV;
- `#` estimated-value flags;
- excitation-origin codes and isomer-order uncertainty/reversal flags;
- half-life text, units, uncertainty text, spin/parity, ENSDF year, and the raw decay-data field;
- original source line number and element label.

The parser intentionally does **not** convert half-lives to seconds, infer missing decay branches, parse branch intensities into probabilities, or construct `DecayBranchScheme` values. NUBASE's own format notes that some final branch intensities are inferred as the remainder to 100%; raw text is retained so that inferred values are not misrepresented as direct measurements.

**Verification:** Rust Core workflow run `49095665253` passed on source commit `10af0ee72892e496ab432586b8da48503db4aaeb`: formatting passed, 103 workspace tests passed, and Clippy passed with warnings denied.


### 11.1. SI half-life and decay-field interpretation

The fixed-width parser now normalizes finite half-lives to seconds while retaining source text and source units. The unit table covers the NUBASE2026 values encountered in the official ASCII file: (ys), (zs), (as), (fs), (ps), (ns), (us), (ms), (s), (m), (h), (d), (y), and scaled years (ky), (My), (Gy), (Ty), (Py), (Ey), (Zy), and (Yy). Scaled-year conversion uses a Julian year of 365.25 days. Stable `stbl` entries are distinct from finite values. A `#` estimate marker and a `~` approximate marker are preserved separately. Inequality limits (such as `>9` or `<1.4`) and unknown units are not converted to exact finite half-lives. If the uncertainty field is itself a limit/annotation (for example `>550ns`), the central half-life remains available while its scalar uncertainty is left absent and the raw uncertainty field remains preserved.

The decay/abundance field is split on semicolons into typed metadata records. The parser distinguishes `IS` isotopic-abundance records from decay-mode records and preserves the raw token, mode label, optional bracket annotation, and intensity syntax. It recognizes:
- exact numeric intensities with the trailing uncertainty digits retained as raw text;
- approximate values prefixed by `~`;
- upper/lower limits prefixed by `<` or `>`;
- unknown (`?`) and unspecified intensity values.

It does **not** convert trailing uncertainty digits into an absolute uncertainty because that requires applying the exact decimal-place convention of each token, nor does it infer physical product inventories from mode labels. NUBASE's ASCII header explicitly warns that, for some entries, the final branch intensity is inferred by subtracting other listed intensities from 100%. The flat ASCII representation does not attach a per-token provenance flag for that inference. Therefore this parser never labels every numeric token as a direct measurement and never silently renormalizes a partial set. A future importer must preserve explicit-vs-inferred provenance by comparing the printed evaluation or an authoritative structured source before constructing transition probabilities.

This layer is **evaluated-data metadata**, not yet a decay-network importer. It does not create daughter nuclear states, emitted-particle product lists, energy-allowed channels, or validated branch schemes.

Official field map and examples: https://www.anl.gov/sites/www/files/2026-11/nubase.mas26.txt

## 12. Current implementation status

- Radioactive-decay expected-population and two-member Bateman kernels: implemented.
- Typed multi-branch decay schemes and local conservation validation: implemented.
- Constant-rate multi-branch decay-network generator/operator: implemented and CI-verified.
- AME2026/NUBASE2026 research and source selection: documented here.
- Initial neutral-atomic beta-minus, beta-plus, and electron-capture Q-value kernels: implemented and CI-verified.
- AME2026 fixed-width atomic-mass parser: implemented and CI-verified.
- NUBASE2026 fixed-width evaluated-state, SI half-life, and conservative decay-intensity metadata parser: implemented; CI verification for the latest decay-field extension is pending. Transition-product mapping and branch-probability conversion remain open.
- AME covariance ZIP parser, atomic/nuclear mass conversion API, alpha/separation Q-values, and complete Q-value uncertainty model: not implemented.
- Stiff finite-time network solver: not implemented.
- Full nuclear reaction network and BBN/stars integration: not implemented.

## 13. References

- Argonne National Laboratory, Atomic Mass Data Resources (AME2026/NUBASE2026 file inventory and citation guidance): https://www.anl.gov/phy/atomic-mass-data-resources
- AME2026, *Chinese Physics C* 50, 120002 (2026): https://doi.org/10.1088/1674-1137/aebcec
- AME2026, *Chinese Physics C* 50, 120003 (2026): https://doi.org/10.1088/1674-1137/aebceb
- F. G. Kondev et al., “The NUBASE2026 Evaluation of Fundamental Nuclear Physics Properties,” *Chinese Physics C* 50, 120001 (2026): https://doi.org/10.1088/1674-1137/aebced (publisher page lists online availability 2026-12-15)
- NIST, CODATA recommended values of the fundamental physical constants: https://physics.nist.gov/cuu/Constants/index.html
- NIST unified atomic mass unit energy equivalent: \(u c^2=931.49410372(29)\,\mathrm{MeV}\), CODATA 2022.


## 14. NUBASE2026 decay-field grammar audit — 2026-12-13

The official ASCII source header (lines 20–45) defines the fixed-width BR field and explicitly warns that the final branch in some two- or three-mode entries is calculated as a remainder to 100% in the ASCII representation. The file contains 6,197 physical lines including the header and 6,151 evaluated data records after the comment/header block; consumers must count parsed records rather than equating total file lines with nuclear states. The source header is authoritative for column boundaries and notation.

Official source: https://www.anl.gov/sites/www/files/2026-11/nubase.mas26.txt  
Original evaluation: F. G. Kondev et al., *The NUBASE2026 Evaluation of Fundamental Nuclear Physics Properties*, Chinese Physics C 50 (2026) 120001, DOI: https://doi.org/10.1088/1674-1137/aebced.

### Observed decay-field forms

Representative source rows establish that a robust reader must preserve at least these forms:

| Source form | Meaning for parsing | Safe treatment |
|---|---|---|
| `B-=100`, `EC=10.1 16` | Exact value and raw uncertainty suffix | Preserve numeric central value and uncertainty token separately |
| `B+~100`, `A~100` | Approximate intensity | Keep the approximation qualifier; do not coerce to exact |
| `B+p=?`, `SF ?` | Unknown intensity | Preserve as unknown, not zero |
| `B-A<0.004`, `e+<5.7e-6` | Upper limit | Preserve limit direction and value |
| `A>2.0` | Lower limit | Preserve limit direction and value |
| `B+3p=0.029 +38-19` | Asymmetric uncertainty annotation | Preserve the raw uncertainty expression; do not force it into a symmetric scalar |
| `B-=100[gs=0,m=100]` | State-specific bracket annotation | Preserve annotation separately from the branch intensity |
| `IS=99.9855 78` | Isotopic abundance, not a decay branch | Keep the distinct datum kind |
| `B-=100;B-n=86 6;B-2n=5 2` | Multiple semicolon-delimited modes | Preserve each mode independently; do not infer daughter products from labels alone |

These forms occur in the official source, including examples around the $^{14}\mathrm{Be}$ row, $^{24}\mathrm{Ne}$, $^{143}\mathrm{Pm}$, $^{23}\mathrm{Si}$, and the superheavy-element entries. The notation is not a complete transition-product schema: mode labels such as beta-delayed particle emission and fission do not, by themselves, identify all daughter nuclear states or emitted-particle inventories.

### Parser coverage and current boundary

The Rust parser recognizes semicolon-delimited tokens, separates mode labels from their intensity notation, distinguishes `IS` from decay modes, and preserves exact/approximate/limit/unknown/unspecified intensity states. It stores uncertainty suffixes as raw text, including asymmetric forms, and retains bracket annotations. Numeric parsing is deliberately limited to the central intensity or limit; uncertainty strings are not converted into absolute uncertainties because the ASCII representation's suffix conventions require a separate, rigorously validated interpretation.

New regression tests cover:
- approximate and unknown forms (`B+~100`, `B+p=?`, `p~0`, `SF ?`);
- scientific-notation upper limits (`e+<5.7e-6`);
- asymmetric uncertainty preservation (`+38-19`);
- state-specific bracket annotations (`[gs=0,m=100]`).

**Verification status:** these tests were added in source commit `b5d4fcb14e7100af7381fb50e2a003b51f7044a1`. A new Rust Core run for this commit has not yet been observed, so the new tests are not yet counted as passing. The prior baseline remains the 117-test pass on commit `0ace570520c688c65db3e108ca7b381cc1c4c3d8`.

**Important distinction:** the source header's remainder-intensity rule is an evaluation-format caveat, not a parser-inferable property of each row. The ASCII file does not attach a reliable direct-versus-inferred flag to every intensity token. The implementation therefore preserves the published tokens without assigning ungrounded provenance labels. No full transition mapping, decay-network importer, or general solver is claimed.

### Remaining acceptance work

1. Compare ambiguous and asymmetric uncertainty forms with the printed evaluation tables or a structured authoritative representation before adding typed uncertainty semantics.
2. Map each decay mode to complete possible daughter states and emitted products only where evaluated evidence supports it.
3. Keep branch-set completeness explicit; never renormalize unknown, omitted, or partially quantified branches.
4. Review the nine marked numeric intensities against the printed evaluation before assigning any semantic meaning to the trailing `#` marker.


### Reproducible whole-file audit command

A dependency-free Rust CLI uses the production parser rather than a parallel regex approximation:

```sh
curl -fL https://nds.iaea.org/amdc/ame2026/nubase.mas26.txt -o nubase.mas26.txt
sha256sum nubase.mas26.txt
cd engine
cargo run -p seedrift-core --bin nubase-audit -- ../nubase.mas26.txt
```

The Rust Core workflow runs this command on every engine change. It downloads the official NUBASE2026 source (falling back from the Argonne endpoint, which returned HTTP 403 to the CI runner, to the official AMDC/IAEA mirror), computes SHA-256, and writes the audit summary to the GitHub Actions run summary. The CLI fails closed if the parsed record count differs from 6,151 or any intensity token remains unparsed.

**Verified full-source audit — 2026-12-13:** workflow run `49103561680` passed. The source was 802,741 bytes, 6,197 physical lines (46 comment/header lines), and 6,151 parsed records. SHA-256:

`59844e2a4b4f4e54e467912fb76ad6d589b4866b5e4aad537b12ecdea8305c4b`

The parser classified 9,203 decay-mode tokens and 289 isotopic-abundance tokens. Across 9,492 intensity tokens it found:
- exact: 6,910;
- approximate: 508;
- greater-than: 18;
- less-than: 85;
- unknown: 1,960;
- unspecified: 2;
- numeric with preserved trailing marker: 9;
- unparsed: **0**.

The nine trailing-`#` cases were previously unparsed. The parser now represents them as `NumericWithMarker`, preserving the numeric central value, any leading approximation/limit qualifier, the exact marker text, and raw uncertainty text. The marker's branch-specific meaning is deliberately not inferred. The two unspecified and 1,960 unknown intensities remain distinct and are not converted to zero.

The versioned machine-readable source pin is `engine/data/nuclear/nubase2026-audit-manifest.json`. The raw source file is not copied into the repository; the manifest records its exact digest, retrieval date, source, citation, and audit counts.

Rust Core verification on commit `20a9e7941d35f0a4d39f78d01af7def29fed5d40`: formatting passed, **128 tests passed**, and Clippy passed with warnings denied. The complete-source audit also passed. This validates the parser against the pinned ASCII distribution; it does not establish direct measurement provenance for every numeric branch intensity or validate decay-product mappings.


## 11. AME2026 reaction-table parser and independent benchmark fixtures

The official AMDC AME2026 distribution publishes two reaction tables in a documented Fortran-formatted layout:
- `rct1.mas26`: two-neutron separation, two-proton separation, alpha-decay Q, double-beta-minus Q, electron-capture/proton Q, and beta-delayed-neutron Q;
- `rct2.mas26`: one-neutron separation, one-proton separation, quadruple-beta-minus Q, deuteron-alpha Q, proton-alpha Q, and neutron-alpha Q.

The header specifies `a1,i3,1x,a3,i3,1x,6(f12.4,f10.4)`. Energies and quoted uncertainties are in keV. The first character is a page-control field. A `#` replaces the decimal point for estimated/non-experimental values; `*` means not calculable. The parser retains raw field text and distinguishes:
- evaluated numeric value;
- extrapolated estimate (including the original `#` text);
- unavailable value (`*`), which is not zero;
- a present central value with unavailable uncertainty.

New Rust module: `engine/crates/seedrift-core/src/ame_reactions2026.rs`. Public parser: `parse_ame2026_reaction_table`. It validates row identity and parses the six ordered value/uncertainty pairs from the source token stream. This is deliberate: the published distribution contains trimmed/variable-padded rows, so fixed byte slicing shifted values across columns. Explicit `*`, trailing `#`, blank trailing fields, and unclassified `-` markers have distinct preserved states; malformed numeric tokens are errors. The `ame-reaction-audit` CLI and Rust Core CI step download and audit both official tables, recording byte counts, hashes, row counts, and syntax-status totals in the workflow summary.

Regression fixtures are based on published AME2026 table values:
- `rct2`, deuterium: (S_n=S_p=2224.57\,\mathrm{keV});
- `rct2`, helium-4: (S_n=20577.62\,\mathrm{keV}), (S_p=19813.87\,\mathrm{keV});
- `rct1`, helium-4: (Q_\alpha=0.0\,\mathrm{keV}) reference value.
Additional tests distinguish a true zero from `*`, and verify estimated `#` markers remain explicit.

**Validation boundary:** these are parser fixtures and selected published-value regression checks. They do not yet establish a whole-table mass-derived comparison, covariance agreement, or uncertainty reconciliation. The mass-derived calculations must use the full-precision `mass.mas26` records and the correct free-neutron/neutral-hydrogen/neutral-helium conventions. Correlated covariance is not assumed absent when the covariance file has not been loaded.

Primary sources:
- AMDC AME2026 table index: https://amdc.impcas.ac.cn/web/masseval.html
- AME2026 `rct1.mas26`: https://amdc.impcas.ac.cn/masstables/Ame2026/rct1.mas26
- AME2026 `rct2.mas26`: https://amdc.impcas.ac.cn/masstables/Ame2026/rct2.mas26
- AME2026 `mass.mas26`: https://amdc.impcas.ac.cn/masstables/Ame2026/mass.mas26
- AME2026 Part I, Chinese Physics C 50, 120002 (2026), DOI 10.1088/1674-1137/aebcec.
- AME2026 Part II, Chinese Physics C 50, 120003 (2026), DOI 10.1088/1674-1137/aebceb.


### Complete AME2026 reaction-table audit — verified 2026-12-13

The Rust Core CI now downloads both official AMDC source files, computes SHA-256, parses every row through the production parser, and reports value-status totals. The workflow uses `set -o pipefail`, so parser failures propagate to the job rather than being hidden by the summary-output pipeline.

Verified workflow run: `49105516615`; code commit: `75ffc6e535a727282ddbf658437ca08b50867d04`. Rust formatting passed, **139 tests passed**, and Clippy passed with warnings denied. Both complete reaction-table audits passed.

| Measure | `rct1.mas26` | `rct2.mas26` |
|---|---:|---:|
| Source bytes | 446,030 | 447,817 |
| SHA-256 | `90d8aef2ea23a16c3816212976b67c3492d83bcea79f9d8a074e6f5fb12a3461` | `2a03bb7795d98a1dc209a01ed0a0e79bccc67fa5e9fbeef3dc78d2748a4a49ac` |
| Physical lines | 3,760 | 3,760 |
| Parsed nuclide rows | 3,527 | 3,527 |
| Value slots | 21,162 | 21,162 |
| Evaluated | 14,048 | 14,121 |
| `#`-marked estimates | 5,348 | 5,443 |
| Explicit `*` unavailable | 1,766 | 1,598 |
| Unspecified trailing fields | 0 | 0 |
| Other/unclassified markers | 0 | 0 |
| Numeric values without uncertainty | 0 | 0 |

Machine-readable source pin: `engine/data/nuclear/ame2026-reaction-audit-manifest.json`. The downloaded source files remain external; their exact bytes are identified by the manifest hashes.

**Interpretation:** every expected six-column slot was classified in both files. This is complete parser coverage for these exact source bytes. It does not by itself prove that every table entry has been independently recalculated, that estimated entries are measurements, or that all uncertainty correlations are propagated.

### Mass-derived regression checks

The Rust benchmark suite now derives:
- (Q_\alpha(^{8}\mathrm{Be})) from AME2026 atomic masses and compares it with the `rct1` value 91.84 keV;
- (S_n(^{4}\mathrm{He})) using the neutral-atom mass difference plus a free neutron and compares it with the `rct2` value 20,577.62 keV;
- (S_p(^{4}\mathrm{He})) using the neutral hydrogen atom and compares it with the `rct2` value 19,813.87 keV.

Each of the three central-value comparisons is within 0.01 keV. The suite also validates a published correlated beta-minus uncertainty benchmark using exact records parsed by \`parse_ame2026_covariance_line\` from AME2026 \`covariance.mas26\` for \(^{3}\mathrm H\rightarrow{}^{3}\mathrm{He}\). The source entries are \(\mathrm{Var}(^{3}H)=0.69260708\times10^{-3}\,\nu^2\), \(\mathrm{Var}(^{3}He)=0.55600220\times10^{-3}\,\nu^2\), and \(\mathrm{Cov}(^{3}H,^{3}He)=0.46663699\times10^{-3}\,\nu^2\), where \(1\,\nu=10^{-9}\,u\). The parser exposes an explicit conversion from \(\nu^2\) to \(u^2\), and the benchmark derives both standard uncertainties from the diagonal variances rather than reusing rounded mass-table uncertainties. The test reproduces \(Q_{\beta^-}=18.59207\,\mathrm{keV}\) with mass-derived standard uncertainty approximately \(0.00001654\,\mathrm{keV}\), consistent with the rounded \(18.59207(2)\,\mathrm{keV}\) result in AME2026 Part II Table B. This validates the parser-to-unit-conversion-to-two-mass-covariance path for this selected benchmark. These checks do not validate all 3,527 rows or every reaction column.

## 12. AME2026 full covariance archive parsing and structural audit

The official AMDC covariance ZIP contains one ASCII member, \`covariance.mas26\`. Its header defines values in nano-amu squared, \(\nu^2\), where \(1\,\nu=10^{-9}\,u\). Each record contains two encoded nuclide-state identifiers and one covariance value. The code convention is \`AAA ZZZ i\`: mass number, proton number, and isomer-state digit. The header defines special codes 11 and 12 for \(\pi^+\) and \(\pi^-\).

Implemented:
- \`engine/crates/seedrift-core/src/ame_covariance2026.rs\`: line parser, typed nuclide/special-particle code, covariance value, source line number, and structural validation.
- \`engine/crates/seedrift-core/src/bin/ame-covariance-audit.rs\`: buffered streaming audit; it does not load the full matrix into memory.
- Rust Core CI downloads the official AMDC ZIP, verifies its archive digest, extracts the ASCII member, hashes the extracted bytes, and runs the streaming audit, including pairwise Cauchy-Schwarz bounds against the diagonal variances.

Verified complete-source audit — workflow \`49106647188\`, code commit \`9b6d9d030eb67b39ab5c61664342c33e458bacef\`:
- ZIP archive: 9,840,759 bytes; SHA-256 \`be0368c4bcd813916e2c1bb586feb9e285507dabe169a55203d252ea2f723f04\`.
- Extracted \`covariance.mas26\`: 62,288,220 bytes; SHA-256 \`445210bd7ee925160a4167276de00af3aea59a383d8634ec5a203458055a43c0\`.
- 1,112,291 physical lines; 1,112,286 covariance records.
- 1,491 unique codes and 1,491 diagonal variances.
- Expected lower-triangle size \(1491\times1492/2=1,112,286\); observed count matches exactly.
- Zero missing diagonal codes; all entries were ordered uniquely in the lower triangle.
- 91,520 negative off-diagonal covariance values (valid signs, not parser errors).
- No special-particle entries occur in this archive version, though the code vocabulary is supported.
- All 1,110,795 off-diagonal records satisfy the necessary pairwise bound \(|C_{ij}|\le\sqrt{C_{ii}C_{jj}}\); violations: 0. Maximum absolute pairwise correlation: 0.9999995981634979.

The machine-readable pin is \`engine/data/nuclear/ame2026-covariance-audit-manifest.json\`. The raw ZIP and extracted source are not committed.

**Validation boundary:** this is a complete structural and parsing audit of the pinned covariance source. It checks finite values, code decoding, non-negative diagonal variances, lower-triangle orientation/order, uniqueness, complete triangular entry count, diagonal coverage, and the pairwise Cauchy-Schwarz bound for every off-diagonal entry. It does **not** yet perform a global positive-semidefinite/eigenvalue test of the full 1,491-by-1,491 matrix. The negative off-diagonal entries must remain signed; they must never be clipped to zero. The selected \(^{3}\mathrm H/^{3}\mathrm{He}\) correlated beta-Q regression validates one published covariance calculation, not every matrix block.


## 13. Global covariance eigenvalue validation — implementation added

A separate dense-matrix validation step is now implemented at \`engine/scripts/audit_ame2026_covariance_psd.py\`. It independently reads the pinned AME2026 covariance source, reconstructs the symmetric \(1491\times1491\) matrix from the complete lower triangle, checks record coverage and diagonal presence, and computes the full symmetric eigenvalue spectrum using NumPy's \`eigvalsh\`.

The test reports:
- Minimum and maximum eigenvalues in \(\nu^2\).
- Spectral scale and an explicitly reported floating-point eigensolver tolerance.
- Total negative eigenvalues, eigenvalues within the roundoff tolerance, and materially negative eigenvalues.
- A pass only when no eigenvalue is below the stated floating-point tolerance.

A two-matrix self-test checks that the numerical routine distinguishes a positive-semidefinite example from a matrix with a negative eigenvalue.

**Important limitation:** the AME file contains rounded published decimal covariance values. A positive-semidefinite result for this rounded matrix is evidence about this pinned numerical representation, not proof that the unrounded fitted covariance estimates are exactly PSD. Conversely, a small negative eigenvalue may reflect source rounding as well as numerical conditioning; the script only excuses the explicitly computed floating-point eigensolver tolerance and does not silently broaden it to absorb source-rounding effects.

The workflow integration was committed in \`76b252c1788f7c040cce3c3f7ca99fe91506af22\`. Full-source workflow run `49108564784` (job `151062835339`) completed successfully for the pinned rounded archive. The minimum eigenvalue was `-2.21796e-5 nu^2`, against an explicitly calculated floating-point tolerance of `4.84897 nu^2`; materially negative eigenvalues: `0`. Result: `PASS_WITH_NUMERICAL_TOLERANCE`. This is a pass for the pinned rounded published matrix under the stated numerical tolerance, not proof that the unrounded fitted covariance estimates are exactly positive semidefinite.

## 14. Selected AME2026 covariance-block API — implementation added

The Rust core now includes `engine/crates/seedrift-core/src/ame_covariance_block2026.rs`, exported from `seedrift-core`. It assembles a requested covariance submatrix from parsed `Ame2026CovarianceEntry` records while preserving the caller's selected-code ordering.

The block API now:
- requires a non-empty, duplicate-free selected-code list;
- requires exactly one source record for every selected lower-triangle pair, including every diagonal;
- ignores records outside the requested block;
- rejects missing or duplicate selected pairs and invalid covariance values;
- mirrors each selected covariance into the symmetric matrix without changing its sign;
- retains the original physical source line number for each matrix element, including both mirrored positions;
- exposes values in the original `nu^2` unit and converts to `u^2` using the explicit factor `10^-18`;
- maps a selected three-code block into `MassCovariance3` in the requested mass-calculation order, rejecting absent or repeated requested codes.

`MassCovariance3` now exposes read-only accessors for its three explicitly ordered covariance components. This makes the parser-to-block-to-Q-value data path inspectable without exposing mutable internal state or silently assuming independence.

### Validation boundary

Unit tests cover symmetric reconstruction, signed negative covariance preservation, unit conversion, source-line provenance, incomplete and duplicate blocks, caller-defined ordering, missing/repeated three-mass selections, and mapping into the mass-calculation covariance type. The mapping test uses a positive-definite synthetic covariance fixture; it is not an additional official AME data benchmark.

**CI status (2026-12-13):** commit `1bed68727e4386d35492c93cc2cfd1fbb0b33ed3` passed `cargo fmt --all -- --check`, the full workspace test suite, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and Linux artifact upload. The NIST Lennard-Jones benchmark and official nuclear-data audits also ran. The NIST comparison failed its pressure screening threshold at density 0.900; the failure is recorded separately and does not invalidate the successful covariance-block unit tests. The official NUBASE2026 audit, both AME2026 reaction-table audits, the full covariance archive structural audit, and the global covariance eigenvalue check all completed successfully. The Rust workflow is therefore **failed overall due to the independent NIST particle benchmark**, not due to covariance parsing or mass-covariance tests.

The API also exposes `from_reader`, which scans a `BufRead` source once, parses every numeric record fail-closed, retains only selected covariance pairs, and preserves physical source line numbers. Its memory use scales with the requested block rather than the full 1,491-by-1,491 archive. A reader regression test covers header skipping, unrelated records, signed selected covariance, and original line-number retention. The next step is to run the extractor against the pinned official archive and connect a real extracted three-mass block to the mass-derived reaction benchmarks. No claim is made that an arbitrary selected block is globally PSD merely because the full rounded archive passed its separate numerical audit.


## 14. Official archive extraction: first real three-mass block

**CI evidence:** Rust Core run [49118966504](https://github.com/RamProjector/SRGG/actions/runs/49118966504), commit `ea83d1babb8864863d64ada1e83a0023d6a11a35`. The workflow downloaded the official AME2026 covariance archive, completed the full streaming structural audit, and executed the new `ame-covariance-block-audit` against the real `covariance.mas26` file.

Selected AME nuclide codes:
- Tritium, `30010`
- Helium-3, `30020`
- Neutron, `10000`

The extractor returned a complete symmetric 3 × 3 block, retained the physical source lines, converted \\(\\nu^2\\) to \\(u^2\\) using the explicit \\(10^{-18}\\) factor, and mapped all three off-diagonal terms into `MassCovariance3`.

| Pair | Covariance (\\(\\nu^2\\)) | Covariance (\\(u^2\\)) | Source line |
|---|---:|---:|---:|
| Tritium–tritium | \\(6.9260708\\times10^{-4}\\) | \\(6.9260708\\times10^{-22}\\) | 15 |
| Tritium–helium-3 | \\(4.6663699\\times10^{-4}\\) | \\(4.6663699\\times10^{-22}\\) | 19 |
| Tritium–neutron | \\(8.3633946\\times10^{-5}\\) | \\(8.3633946\\times10^{-23}\\) | 12 |
| Helium-3–helium-3 | \\(5.5600220\\times10^{-4}\\) | \\(5.5600220\\times10^{-22}\\) | 20 |
| Helium-3–neutron | \\(7.3778610\\times10^{-5}\\) | \\(7.3778610\\times10^{-23}\\) | 16 |
| Neutron–neutron | \\(2.2302790\\times10^{-1}\\) | \\(2.2302790\\times10^{-19}\\) | 6 |

The mirrored matrix entries retain the same originating source line. The mapped terms were:
- first–second: \\(4.6663699\\times10^{-22}\\,u^2\\)
- first–third: \\(8.3633946\\times10^{-23}\\,u^2\\)
- second–third: \\(7.3778610\\times10^{-23}\\,u^2\\)

This closes the previous gap between synthetic reader fixtures and a real official archive extraction. It validates selected-block retrieval, symmetry, provenance, unit conversion, and API mapping for this block. It does **not** by itself validate every selected block, prove the block's PSD independently, or yet constitute a complete end-to-end three-mass reaction-energy benchmark.

The same CI run also reconfirmed:
- NUBASE2026: 6,151 parsed records, 9,203 decay-mode tokens, zero unparsed tokens in the audited intensity classes.
- AME2026 reaction tables: both full-table audits passed.
- Full AME2026 covariance archive: 1,112,286 records and 1,491 diagonal variances; no missing diagonal codes or pairwise Cauchy–Schwarz violations.
- Global rounded covariance matrix: `PASS_WITH_NUMERICAL_TOLERANCE`, with zero materially negative eigenvalues. This remains a numerical audit of the rounded published matrix, not a claim about the unavailable unrounded fit matrix.

The overall Rust workflow remains failed only at the independent NIST Lennard-Jones acceptance gate. The particle benchmark reports \\(p^*=2.26173865\\) against \\(2.544\\) at \\(\\rho^*=0.900\\), residual \\(-0.28226135\\), outside the unchanged \\(0.20\\) screening tolerance. Temperature and potential energy at that point remain close to the reference. The current finite-time MSD diagnostic is not a converged diffusion coefficient. The next particle work must investigate equilibrium structure, RDF/crystalline order, virial sampling, and correlation-aware uncertainty rather than relaxing the acceptance threshold.
