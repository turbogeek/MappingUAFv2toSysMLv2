package S2_Specialization {
  private import ScalarValues::*;

  package S2_PureSysMLComponents {
    part def PureSysML_AntennaArrayLRU;
    part def PureSysML_FlightComputer { attribute processorCores : Integer default := 8; }
    part def PureSysML_PowerDistUnit;
    part def PureSysML_APG81_Radar { attribute peakPowerKW : Real default := 12.5; }
  }

  package S2_LogicalArchitecture {
    private import EnterpriseArchitectureModel::EA_Resources::*;
    part def HighResTrackData_S2 :> SensorTrackInfo { attribute rangeResolutionMeters : Real default := 0.5; }
    port def LogicalRadarPort_S2 :> SensorDataPort { out ref :>> trackFeed : HighResTrackData_S2; }
    action def DetailedRadarSearch_S2 :> ExecuteRadarSearchThread {
      action :>> scanSector {
        out part :>> trackOutData : HighResTrackData_S2;
        action pulseDopplerSweep; action kalmanTrackFilter;
        first pulseDopplerSweep then kalmanTrackFilter;
      }
    }
    part def LogicalRadar_S2 :> RadarResource {
      port pTrackOut : LogicalRadarPort_S2 :>> sensorOut;
      perform action searchSA : DetailedRadarSearch_S2 :>> radarSearch;
    }
    part def UAV_Logical_S2 :> MaritimeUAVResource { part radarSub_S2 : LogicalRadar_S2 :>> radarResource; }
  }

  package S2_PhysicalArchitecture {
    private import S2_PureSysMLComponents::*;
    private import S2_LogicalArchitecture::*;
    part def PhysicalRadar_S2 :> LogicalRadar_S2 { part antennaLRU : PureSysML_AntennaArrayLRU; }
    part def UAV_Physical_S2 :> UAV_Logical_S2 {
      part aesaRadar_S2 : PhysicalRadar_S2 :>> radarSub_S2;
      part flightComputerLRU : PureSysML_FlightComputer;
      part powerDistLRU : PureSysML_PowerDistUnit;
      part omittedFusionNode :>> conceptualFusionNode [0];
      part omittedRelayPod   :>> optionalRelayPod [0];
    }
  }

  package S2_ReverseCOTSIntegration {
    private import ResourcesMetadata::*;
    private import EnterpriseArchitectureModel::EA_Resources::*;
    private import S2_PureSysMLComponents::*;
    #capabilityConfiguration part sarSoS_COTS :> sarSoS {
      #resourcePerformer part deployedCOTSRadar : PureSysML_APG81_Radar;
    }
  }

  package S2_Views {
    private import SysML::*;
    private import DS_Styles::CoreStylesComponents::*;
    private import DS_Styles::CoreStylesComponents::Predicates::*;
    private import DS_Styles::CoreStylesComponents::KerMLStyles::*;
    private import ArchitectureStyleSheets::LayerPredicates::*;
    private import EnterpriseArchitectureModel::EA_Resources::*;
    private import S2_PureSysMLComponents::*;
    private import S2_LogicalArchitecture::*;
    private import S2_PhysicalArchitecture::*;
    private import S2_ReverseCOTSIntegration::*;

    part def 'S2 Metadata Reduction Legend' :> StyleSheet {
      part 'EA Resource & COTS Context' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, (EnterpriseArchitectureModel::EA_Resources.metadata, S2_ReverseCOTSIntegration.metadata)) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#FDE68A"; attribute :>> contentFillColor = "#FFFDF5"; attribute :>> compartmentFillColor = "#FFFDF5"; attribute :>> penColor = "#92400E"; attribute :>> lineWidth = 2; }
      }
      part 'SA Boundary Specializing UAF' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { specializesNamespace(element, (EnterpriseArchitectureModel::EA_Resources.metadata, S2_LogicalArchitecture.metadata)) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#FFEDD5"; attribute :>> contentFillColor = "#FFF8F0"; attribute :>> compartmentFillColor = "#FFF8F0"; attribute :>> penColor = "#EA580C"; attribute :>> lineWidth = 3; }
      }
      part 'Pure SysML v2 Leaf & COTS Components' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, S2_PureSysMLComponents.metadata) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#BFDBFE"; attribute :>> contentFillColor = "#F5FAFF"; attribute :>> compartmentFillColor = "#F5FAFF"; attribute :>> penColor = "#1D4ED8"; attribute :>> lineWidth = 2; }
      }
    }

    view s2_MetadataReductionComparisonView : DS_Views::SymbolicViews::gv {
      doc /* Solution 2 boundary UAF inheritance vs. pure leaf LRUs & COTS reuse (Figures 3A & 3B). */
      part : 'S2 Metadata Reduction Legend' :> explicitlyAppliedStyleSheets;
      expose 'S2 Metadata Reduction Legend';
      expose EnterpriseArchitectureModel::EA_Resources::MaritimeUAVResource::**;
      expose EnterpriseArchitectureModel::EA_Resources::RadarResource::**;
      expose EnterpriseArchitectureModel::EA_Resources::ExecuteRadarSearchThread::**;
      expose S2_LogicalArchitecture::**;
      expose S2_PhysicalArchitecture::**;
      expose S2_PureSysMLComponents::**;
      expose S2_ReverseCOTSIntegration::**;
      filter istype SysML::Systems::PartDefinition | istype SysML::Systems::ActionDefinition
        | istype SysML::Systems::PartUsage | istype SysML::Systems::ActionUsage
        | hastype KerML::Specialization | hastype KerML::FeatureMembership
        | KerML::Root::Element::declaredName == "S2 Metadata Reduction Legend";
      filter not (istype SysML::Systems::MetadataUsage);
      filter not KerML::Root::Element::isLibraryElement;
    }

    package UAF_Grid_Diagnostic {
      private import 'Resources Views'::*;
      view s2_UAFVisibilityDiagnosticView : 'Resources Taxonomy Diagram', DS_Views::SymbolicViews::gv {
        doc /* Diagnostic UAF Grid view: inherits 'filter istype System' from 'Resources Views'. */
        expose S2_LogicalArchitecture::**;
        expose S2_PhysicalArchitecture::**;
        expose S2_PureSysMLComponents::**;
      }
    }
  }
}
