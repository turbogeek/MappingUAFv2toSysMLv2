package S1_Encapsulation {
  private import ScalarValues::*;

  package S1_EncapsulatedRefinement {
    private import ResourcesMetadata::*;
    private import EnterpriseArchitectureModel::EA_Resources::*;

    port def LogicalSensorBusPort :> SensorDataPort;
    action def LogicalRadarSearch :> ExecuteRadarSearchThread {
      action :>> scanSector {
        action waveformScheduleStep;
        action dopplerFilterStep;
        first waveformScheduleStep then dopplerFilterStep;
      }
    }
    part def LogicalRadarSubsystem :> RadarResource {
      port logicalTrackPort : LogicalSensorBusPort :>> sensorOut;
      perform action logicalRadarSearch : LogicalRadarSearch :>> radarSearch;
    }
    part def LogicalFlightController {
      state flightControlModes {
        entry; then Standby;
        state Standby;
        state SearchPattern;
        transition Standby_to_Search first Standby then SearchPattern;
      }
    }
    part def LogicalPowerMgmt;

    #system part def UAV_LogicalSystem_S1 :> MaritimeUAVResource {
      part logicalRadar : LogicalRadarSubsystem :>> radarResource;
      part logicalFlightCtrl : LogicalFlightController;
      part logicalPowerManager : LogicalPowerMgmt [0..1];
    }

    port def SpaceWireTrackPort :> LogicalSensorBusPort;
    port def HighVoltageDCPort;
    part def AntennaArrayLRU_HW;
    part def RadarExciterReceiverLRU_HW;

    part def AESARadarUnit_HW :> LogicalRadarSubsystem {
      attribute achievedRangeKm : Real default := 195.0;
      port spaceWireOut : SpaceWireTrackPort :>> logicalTrackPort;
      part antennaArrayLRU : AntennaArrayLRU_HW;
      part exciterReceiverLRU : RadarExciterReceiverLRU_HW;
    }
    part def EmbeddedTrackFusionSW;
    part def DualRedundantFCC_HW :> LogicalFlightController {
      attribute clockSpeedMHz : Real default := 1200.0;
      part trackFusionSW : EmbeddedTrackFusionSW;
    }
    part def LiIonBatteryPack_HW;
    part def SmartPowerDistUnit_HW;
    part def LiquidCoolingLoop_HW;

    #system part def UAV_PhysicalSystem_S1 :> UAV_LogicalSystem_S1 {
      port hvBusPort : HighVoltageDCPort;
      part aesaRadarHW : AESARadarUnit_HW :>> logicalRadar;
      part dualRedundantFCC : DualRedundantFCC_HW :>> logicalFlightCtrl;
      part primaryBatteryPack : LiIonBatteryPack_HW;
      part smartPDU : SmartPowerDistUnit_HW;
      part liquidCoolingLoop : LiquidCoolingLoop_HW;
      part omittedFusionNode :>> conceptualFusionNode [0];
      part omittedRelayPod   :>> optionalRelayPod [0];
      part omittedPowerMgr   :>> logicalPowerManager [0];
    }

    #capabilityConfiguration part sarSoS_S1 :> sarSoS {
      #system part uavPhysicalSystem : UAV_PhysicalSystem_S1 :>> uavSystemResource;
    }
  }

  package S1_DiamondMergePattern {
    private import ResourcesMetadata::*;
    private import EnterpriseArchitectureModel::EA_Resources::*;
    private import S1_EncapsulatedRefinement::*;

    #capabilityConfiguration part sarSoS_ExplicitEA : SAR_CapabilityConfig {
      #system part eaUavInstance : MaritimeUAVResource :>> uavSystemResource {
        part eaRadarSlot  :>> radarResource;
        part eaFusionSlot :>> conceptualFusionNode;
        part eaRelaySlot  :>> optionalRelayPod;
      }
    }
    #capabilityConfiguration part sarSoS_S1_DiamondMerged :> sarSoS_ExplicitEA {
      #system part uavPhysicalMerged : UAV_PhysicalSystem_S1 :>> eaUavInstance {
        part mergedRadarHW : AESARadarUnit_HW :>> UAV_PhysicalSystem_S1::aesaRadarHW, sarSoS_ExplicitEA::eaUavInstance::eaRadarSlot;
        part mergedOmittedFusion :>> UAV_PhysicalSystem_S1::omittedFusionNode, sarSoS_ExplicitEA::eaUavInstance::eaFusionSlot [0];
        part mergedOmittedRelay  :>> UAV_PhysicalSystem_S1::omittedRelayPod, sarSoS_ExplicitEA::eaUavInstance::eaRelaySlot [0];
      }
    }
  }

  package S1_Views {
    private import SysML::*;
    private import DS_Styles::CoreStylesComponents::*;
    private import DS_Styles::CoreStylesComponents::Predicates::*;
    private import DS_Styles::CoreStylesComponents::KerMLStyles::*;
    private import ArchitectureStyleSheets::LayerPredicates::*;
    private import EnterpriseArchitectureModel::EA_Resources::*;
    private import S1_EncapsulatedRefinement::*;
    private import S1_DiamondMergePattern::*;

    part def 'S1 Encapsulation and Physical Refinement Legend' :> StyleSheet {
      part 'EA Resource Baseline' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, EnterpriseArchitectureModel::EA_Resources.metadata) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#FDE68A"; attribute :>> contentFillColor = "#FFFDF5"; attribute :>> compartmentFillColor = "#FFFDF5"; attribute :>> penColor = "#92400E"; attribute :>> lineWidth = 2; }
      }
      part 'Encapsulated SA Refinement (UAF Lineage)' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, (S1_EncapsulatedRefinement.metadata, S1_DiamondMergePattern.metadata)) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#FFEDD5"; attribute :>> contentFillColor = "#FFF8F0"; attribute :>> compartmentFillColor = "#FFF8F0"; attribute :>> penColor = "#EA580C"; attribute :>> lineWidth = 3; }
      }
    }

    view s1_EncapsulatedRefinementChainView : DS_Views::SymbolicViews::gv {
      doc /* Solution 1 encapsulated classifier refinement & Pattern 2A [0] suppression (Figures 2A & 2B). */
      part : 'S1 Encapsulation and Physical Refinement Legend' :> explicitlyAppliedStyleSheets;
      expose 'S1 Encapsulation and Physical Refinement Legend';
      expose EnterpriseArchitectureModel::EA_Resources::MaritimeUAVResource::**;
      expose EnterpriseArchitectureModel::EA_Resources::RadarResource::**;
      expose S1_EncapsulatedRefinement::**;
      filter istype SysML::Systems::PartDefinition | istype SysML::Systems::PartUsage
        | istype SysML::Systems::StateUsage | hastype KerML::Specialization | hastype KerML::FeatureMembership
        | KerML::Root::Element::declaredName == "S1 Encapsulation and Physical Refinement Legend";
      filter not (istype SysML::Systems::MetadataUsage);
      filter not KerML::Root::Element::isLibraryElement;
    }

    view s1_PhysicalSystemUsageView : DS_Views::SymbolicViews::gv {
      part : 'S1 Encapsulation and Physical Refinement Legend' :> explicitlyAppliedStyleSheets;
      expose 'S1 Encapsulation and Physical Refinement Legend';
      expose EnterpriseArchitectureModel::EA_Resources::SAR_CapabilityConfig::**;
      expose EnterpriseArchitectureModel::EA_Resources::sarSoS::**;
      expose S1_EncapsulatedRefinement::UAV_PhysicalSystem_S1;
      expose S1_EncapsulatedRefinement::sarSoS_S1::**;
      filter istype SysML::Systems::PartDefinition | istype SysML::Systems::PartUsage
        | hastype KerML::Specialization | hastype KerML::FeatureMembership
        | KerML::Root::Element::declaredName == "S1 Encapsulation and Physical Refinement Legend";
      filter not (istype SysML::Systems::MetadataUsage);
      filter not KerML::Root::Element::isLibraryElement;
    }

    view s1_DiamondMergePatternView : DS_Views::SymbolicViews::gv {
      part : 'S1 Encapsulation and Physical Refinement Legend' :> explicitlyAppliedStyleSheets;
      expose 'S1 Encapsulation and Physical Refinement Legend';
      expose EnterpriseArchitectureModel::EA_Resources::MaritimeUAVResource::**;
      expose S1_EncapsulatedRefinement::UAV_PhysicalSystem_S1::**;
      expose S1_DiamondMergePattern::**;
      filter istype SysML::Systems::PartDefinition | istype SysML::Systems::PartUsage
        | hastype KerML::Specialization | hastype KerML::FeatureMembership
        | KerML::Root::Element::declaredName == "S1 Encapsulation and Physical Refinement Legend";
      filter not (istype SysML::Systems::MetadataUsage);
      filter not KerML::Root::Element::isLibraryElement;
    }
  }
}
