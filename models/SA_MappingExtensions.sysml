package SA_MappingExtensions {
  doc /* Domain-free cross-boundary visualization metadata for Allocate, Derive, Satisfy, and Refine (0 UAF imports). */
  package SA_MappingLibrary {
    private import ScalarValues::*;
    private import SysML::*;
    private import Allocations::*;

    enum def AllocationDispositionKind {
      enum MappedToEA;
      enum UnmappedIntentionalSADesign;
      enum DeferredFutureIncrement;
    }

    allocation def <EA_Allocate> 'EA to SA Allocation' :> Allocation {
      attribute disposition : AllocationDispositionKind default := AllocationDispositionKind::MappedToEA;
      attribute mappingRationale : String default := "";
    }

    abstract allocation eaToSaAllocations : 'EA to SA Allocation' [0..*] nonunique :> allocations;

    part def SAUnmappedDispositionScope {
      part powerAndElectricalInfrastructure;
      part thermalCoolingInfrastructure;
      part internalPlatformMiddleware;
    }
    part saUnmappedDesignScope : SAUnmappedDispositionScope;
  }

  package SA_MappingMetadata {
    private import ScalarValues::*;
    private import Metaobjects::SemanticMetadata;
    private import SysML::*;
    private import SA_MappingLibrary::*;

    metadata def <eaAllocate> 'EA to SA Allocation Metadata' :> SemanticMetadata {
      :>> annotatedElement : SysML::Systems::AllocationUsage;
      :>> baseType = eaToSaAllocations meta SysML::Systems::AllocationUsage;
    }

    metadata def <eaDerive> 'EA to SA Derivation Metadata' {
      :>> annotatedElement : SysML::Systems::ConnectionUsage;
      attribute derivationRationale : String default := "";
    }

    metadata def <eaSatisfy> 'EA to SA Satisfaction Metadata' {
      :>> annotatedElement : SysML::Systems::SatisfyRequirementUsage;
      attribute verificationRationale : String default := "";
    }

    metadata def <eaRefine> 'EA to SA Refinement Metadata' {
      :>> annotatedElement : SysML::Dependency;
      attribute refinementRationale : String default := "";
    }
  }
}
