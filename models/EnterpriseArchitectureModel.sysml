package EnterpriseArchitectureModel {
  doc /* Shared 3-layer Maritime SAR UAF v2 baseline (Strategy -> Operational/Mission -> Resources). */
  private import ScalarValues::*;

  package EA_Strategy {
    private import StrategicMetadata::*;
    private import RequirementDerivation::*;

    #enterprise part coastGuardEnterprise {
      #driver item arcticTrafficGrowth;
      #opportunity item autonomousISR;
      #presents allocate arcticTrafficGrowth to autonomousISR;
    }
    #need requirement def MaritimeSurveillanceNeed {
      subject systemAsset : EA_Resources::MaritimeUAVResource;
    }
    #need requirement <'EA-NEED-01'> eaSurveillanceNeed : MaritimeSurveillanceNeed;

    #initiativeObjective requirement def DetectionRangeObjective {
      subject radarAsset : EA_Resources::RadarResource;
      attribute actualRangeKm : Real;
      require constraint { actualRangeKm >= 150.0 }
    }
    #initiativeObjective requirement <'EA-OBJ-01'> eaDetectionObj : DetectionRangeObjective;

    #initiativeObjective requirement def AvailabilityObjective {
      subject targetAsset;
      attribute availabilityRatio : Real;
      require constraint { availabilityRatio >= 0.99 }
    }
    #initiativeObjective requirement <'EA-OBJ-02'> eaAvailabilityObj : AvailabilityObjective;

    #derivation connection needToRangeDerivation { end #original ::> eaSurveillanceNeed; end #derive ::> eaDetectionObj; }
    #derivation connection needToAvailabilityDerivation { end #original ::> eaSurveillanceNeed; end #derive ::> eaAvailabilityObj; }
  }

  package EA_Operational {
    private import StrategicMetadata::*;
    private import MissionLibrary::*;
    private import MissionMetadata::*;
    private import OperationalMetadata::*;
    private import EA_Strategy::*;

    #operationalInformation item def VesselDistressInfo;
    #operationalPerformer part def RescueCoordinationCenter {
      #operationalInformation item distressAlert : VesselDistressInfo;
    }
    #operationalPerformer part rescueOpsCenter : RescueCoordinationCenter;

    #mission part def SearchAndRescueMission {
      attribute :>> kind = MissionKind::MajorOperation;
      #missionThread action sarMissionThread {
        #missionTask action locateDistressVessel {
          out item distressFix : VesselDistressInfo :>> outPins;
        }
      }
    }
    #mission part sarMission : SearchAndRescueMission;
    #motivates allocate coastGuardEnterprise.autonomousISR to sarMission;
    dependency OpportunityToNeedTrace from eaSurveillanceNeed to coastGuardEnterprise::autonomousISR;
  }

  package EA_Resources {
    private import CoreMetadata::*;
    private import MissionMetadata::*;
    private import ResourcesMetadata::*;
    private import EA_Strategy::*;
    private import EA_Operational::*;

    #resourceInformation part def SensorTrackInfo;
    #resourcePort port def SensorDataPort { out ref trackFeed : SensorTrackInfo; }

    #missionEngineeringThread action def ExecuteRadarSearchThread {
      #missionEngineeringTask action scanSector { out part trackOutData : SensorTrackInfo :>> outPins; }
      #missionEngineeringTask action transmitTrack {
        out ref :>> outPins [0];
        in part trackInData : SensorTrackInfo :>> inPins;
      }
      first scanSector then transmitTrack;
    }

    #resourcePerformer part def RadarResource {
      attribute targetRangeKm : Real default := 160.0;
      attribute baselineAvailability : Real default := 0.992;
      #resourcePort port sensorOut : SensorDataPort;
      perform action radarSearch : ExecuteRadarSearchThread;
    }
    #resourcePerformer part def ConceptualTrackFusion;
    #resourcePerformer part def OptionalSatcomRelay;

    #system part def MaritimeUAVResource {
      #resourcePort port telemetryOut : SensorDataPort;
      #resourcePerformer part radarResource : RadarResource;
      #resourcePerformer part conceptualFusionNode : ConceptualTrackFusion [0..1];
      #resourcePerformer part optionalRelayPod : OptionalSatcomRelay [0..1];
      perform action uavSearchThread : ExecuteRadarSearchThread;
    }
    #capabilityConfiguration part def SAR_CapabilityConfig {
      #system part uavSystemResource : MaritimeUAVResource;
    }
    #capabilityConfiguration part sarSoS : SAR_CapabilityConfig;

    #implements allocate sarSoS.uavSystemResource.radarResource.radarSearch.scanSector
      to sarMission.sarMissionThread.locateDistressVessel;
    satisfy eaSurveillanceNeed by sarSoS.uavSystemResource;
    satisfy eaDetectionObj by sarSoS.uavSystemResource.radarResource {
      attribute :>> actualRangeKm = sarSoS.uavSystemResource.radarResource.targetRangeKm;
    }
  }

  package EA_Views {
    private import SysML::*;
    private import DS_Styles::CoreStylesComponents::*;
    private import DS_Styles::CoreStylesComponents::Predicates::*;
    private import DS_Styles::CoreStylesComponents::KerMLStyles::*;
    private import ArchitectureStyleSheets::LayerPredicates::*;
    private import EA_Strategy::*;
    private import EA_Operational::*;
    private import EA_Resources::*;

    part def 'EA Baseline Layer Legend' :> StyleSheet {
      part 'EA Strategy Layer' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, EA_Strategy.metadata) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#FDE68A"; attribute :>> contentFillColor = "#FFFDF5"; attribute :>> compartmentFillColor = "#FFFDF5"; attribute :>> penColor = "#92400E"; attribute :>> lineWidth = 2; }
      }
      part 'EA Operational & Mission Layer' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, EA_Operational.metadata) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#BBF7D0"; attribute :>> contentFillColor = "#F4FBF4"; attribute :>> compartmentFillColor = "#F4FBF4"; attribute :>> penColor = "#15803D"; attribute :>> lineWidth = 2; }
      }
      part 'EA Resources Layer' :> rule {
        part :>> condition : FreeFormCondition { calc :>> test { isMemberOfNamespace(element, EA_Resources.metadata) } }
        part :>> style : ShapeStyle { attribute :>> fillColor = "#FED7AA"; attribute :>> contentFillColor = "#FFF9F0"; attribute :>> compartmentFillColor = "#FFF9F0"; attribute :>> penColor = "#C2410C"; attribute :>> lineWidth = 2; }
      }
    }

    view eaBaselineOverview : DS_Views::SymbolicViews::gv {
      doc /* End-to-end 3-layer UAF v2 baseline view (Paper Figure 1). */
      part : 'EA Baseline Layer Legend' :> explicitlyAppliedStyleSheets;
      expose 'EA Baseline Layer Legend';
      expose EA_Strategy::**; expose EA_Operational::**; expose EA_Resources::**;
      filter istype SysML::Systems::PartDefinition | istype SysML::Systems::PartUsage
        | istype SysML::Systems::ItemUsage | istype SysML::Systems::ActionDefinition
        | istype SysML::Systems::ActionUsage | istype SysML::Systems::RequirementUsage
        | istype SysML::Systems::SatisfyRequirementUsage | istype SysML::Systems::AllocationUsage
        | istype SysML::Systems::ConnectionUsage | istype SysML::Dependency
        | hastype KerML::Connector | hastype KerML::Specialization | hastype KerML::FeatureMembership
        | KerML::Root::Element::declaredName == "EA Baseline Layer Legend";
      filter not (istype SysML::Systems::MetadataUsage);
      filter not KerML::Root::Element::isLibraryElement;
    }
  }
}
