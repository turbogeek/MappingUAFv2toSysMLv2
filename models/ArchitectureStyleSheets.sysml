package ArchitectureStyleSheets {
  doc /* Zero-touch package, specialization, and per-relationship bridge predicates for DS_Styles legends. */
  package LayerPredicates {
    private import ScalarValues::*;
    private import SequenceFunctions::*;
    private import SysML::*;

    calc def isMemberOfNamespace {
      in element : Metaobjects::Metaobject;
      in namespaces : Metaobjects::Metaobject [1..*];
      return : Boolean;
      SequenceFunctions::intersection(
        ((element as KerML::Root::Element).owner,
         (element as KerML::Root::Element).owner.owner,
         (element as KerML::Root::Element).owner.owner.owner,
         (element as KerML::Root::Element).owner.owner.owner.owner,
         (element as KerML::Root::Element).owner.owner.owner.owner.owner),
        namespaces
      ) != null
    }

    calc def specializesNamespace {
      in element : Metaobjects::Metaobject;
      in eaNamespaces : Metaobjects::Metaobject [1..*];
      return : Boolean;
      SequenceFunctions::intersection(
        ((element as KerML::Classifier).ownedSubclassification.superclassifier.owner,
         (element as KerML::Feature).type.owner,
         ((element as KerML::Feature).type as KerML::Classifier).ownedSubclassification.superclassifier.owner),
        eaNamespaces
      ) != null
    }

    calc def isBridgeAllocation {
      in element : Metaobjects::Metaobject;
      in bridgeNamespaces : Metaobjects::Metaobject [1..*];
      return : Boolean;
      ((element as SysML::Systems::AllocationUsage) != null) & isMemberOfNamespace(element, bridgeNamespaces)
    }

    calc def isBridgeDerivation {
      in element : Metaobjects::Metaobject;
      in bridgeNamespaces : Metaobjects::Metaobject [1..*];
      return : Boolean;
      ((element as SysML::Systems::ConnectionUsage) != null) & isMemberOfNamespace(element, bridgeNamespaces)
    }

    calc def isBridgeSatisfaction {
      in element : Metaobjects::Metaobject;
      in bridgeNamespaces : Metaobjects::Metaobject [1..*];
      return : Boolean;
      ((element as SysML::Systems::SatisfyRequirementUsage) != null) & isMemberOfNamespace(element, bridgeNamespaces)
    }

    calc def isBridgeRefinement {
      in element : Metaobjects::Metaobject;
      in bridgeNamespaces : Metaobjects::Metaobject [1..*];
      return : Boolean;
      ((element as SysML::Dependency) != null) & isMemberOfNamespace(element, bridgeNamespaces)
    }
  }
}
