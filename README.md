# MappingUAFv2toSysMLv2

Examples and libraries that support patterns for mapping UAF v2 to SysML v2.

These are the models behind the paper *Linking UAFv2 and SysMLv2 Models: Achieving Alignment Across Enterprise, Mission and System Architectures on a KerML Foundation*, by James N. Martin and Daniel Brookshier, prepared for the INCOSE International Symposium 2027. The example throughout is a maritime search and rescue (SAR) mission that uses an unmanned aircraft.

## Status

- The models were built on the **beta** of UAF v2 and on SysML v2.0. Both are still changing, so expect small updates here.
- The bridge metadata in `SA_MappingExtensions.sysml` was created for the patterns in the paper. It is not part of the UAF v2 beta libraries. The authors intend to submit it as part of UAF v2.

## What you need

- A SysML v2 tool. The models were checked in CATIA Magic 26xR2.
- The **UAF v2 beta libraries**, for every file except `ArchitectureStyleSheets.sysml` and `SA_MappingExtensions.sysml`. They are not included here. Get them from the Object Management Group (OMG).
- The CATIA Magic style and view libraries (`DS_Styles` and `DS_Views`), for the color legends and views. In another tool, leave out the packages whose names end in `Views`.

## Models

Load the files in this order. All of them are in [`models`](models).

| File | What it shows | Where in the paper |
|---|---|---|
| [`ArchitectureStyleSheets.sysml`](models/ArchitectureStyleSheets.sysml) | Rules that color elements by package, specialization, and bridge relationship | Appendix A.1 |
| [`SA_MappingExtensions.sysml`](models/SA_MappingExtensions.sysml) | The bridge metadata: `#eaAllocate`, `#eaDerive`, `#eaSatisfy`, `#eaRefine` | Section 3.2, Appendix A.2 |
| [`EnterpriseArchitectureModel.sysml`](models/EnterpriseArchitectureModel.sysml) | The shared UAF v2 enterprise architecture (EA): strategy, operations and mission, resources | Figure 1, Appendix A.3 |
| [`Solution1_Encapsulation.sysml`](models/Solution1_Encapsulation.sysml) | Solution 1: the system architecture (SA) refines the UAF elements directly | Section 4.1, Figures 2A and 2B, Appendix A.4 |
| [`Solution2_SpecializationAndRedefinition.sysml`](models/Solution2_SpecializationAndRedefinition.sysml) | Solution 2: the SA specializes UAF elements at the boundary, with plain SysML v2 parts below it | Section 4.2, Figures 3A and 3B, Appendix A.5 |
| [`S3_Allocation.sysml`](models/S3_Allocation.sysml) | Solution 3: a separate SA, linked by `#eaAllocate` and `#eaRefine` | Section 4.3, Figures 4A to 4C, Appendix A.6 |
| [`S4_Requirements.sysml`](models/S4_Requirements.sysml) | Solution 4: a separate SA, linked through requirements by `#eaDerive` and `#eaSatisfy` | Section 4.4, Figures 5A and 5B, Appendix A.7 |
| [`S5_Combined_S3_S4.sysml`](models/S5_Combined_S3_S4.sysml) | Solution 5: Solutions 3 and 4 combined, with SA elements that have no EA counterpart recorded as such | Section 4.5, Figures 6A to 6C, Appendix A.8 |
| [`AllocationRollup.sysml`](models/AllocationRollup.sysml) | A short example of allocations nested inside a parent allocation, from EA to logical to physical | Section 4.6, Figures 7A to 8B, Appendix A.9 |

You don't need all of them at once:

- **Solutions 1 and 2** each need the style sheets and the EA model.
- **Solutions 3, 4, and 5** each need the style sheets, the bridge metadata, and the EA model.
- **`AllocationRollup.sysml`** needs only the style sheets and the bridge metadata. It is the easiest place to start.

Solutions 3, 4, and 5 and the short example include saved diagram layouts (Diagram Interchange). In CATIA Magic, use the import that includes diagrams. The EA model and Solutions 1 and 2 have no saved layouts.

## Bridge metadata

| Prefix | Use it on | Meaning |
|---|---|---|
| `#eaAllocate` | `allocation` | An EA element is allocated to an SA element. Solution 5 also uses it to record SA elements that have no EA counterpart |
| `#eaDerive` | `#derivation connection` | An SA requirement is derived from an EA requirement |
| `#eaSatisfy` | `satisfy` | An SA element satisfies a requirement that traces to the EA |
| `#eaRefine` | `dependency` | An SA definition refines an EA definition |

`SA_MappingExtensions.sysml` imports nothing from UAF, so using the metadata does not bring UAF into the system model.

This mapping from `AllocationRollup.sysml` has one top-level trace that contains the detailed ones. The nested allocations reach their parts through the named ends of the parent allocation, `resource` and `logical`:

```sysml
#eaAllocate allocation eaToLogical allocate resource ::> uavResource to logical ::> uavLogical {
  #eaAllocate allocation radarToLogical allocate resource.radar to logical.logicalRadar;
  #eaAllocate allocation searchToDetect allocate resource.radar.searchSector to logical.logicalRadar.detectTargets;
  #eaAllocate allocation fusionToCorrelator allocate resource.trackFusion to logical.trackCorrelator;
}
```

## License

[MIT](LICENSE). The UAF v2 and CATIA Magic libraries that the models use are separate and have their own terms.
