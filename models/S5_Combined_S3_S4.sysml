package S5_Combined_S3_S4 {
    private import ScalarValues::*;
    package S5_SystemArchitecture {
        package S5_Logical {
            port def LogicalTrackBusPort;
            action def LogicalRadarSearch_S5 {
                action scheduleWaveform;
                action extractTargetTracks;
                succession __unnamed24 first scheduleWaveform then extractTargetTracks;
            }
            part def LogicalRadarSub_S5 {
                attribute specRangeKm : Real default := 190.0;
                port trackOut : LogicalTrackBusPort;
                perform action radarSearchLogical : LogicalRadarSearch_S5;
            }
            part def LogicalTrackCorrelator_S5;
            part def UAV_Logical_S5 {
                port telemetryOutPort : LogicalTrackBusPort;
                part logicalRadar : LogicalRadarSub_S5;
                part trackCorrelator : LogicalTrackCorrelator_S5;
            }
            part uavLogical_S5 : UAV_Logical_S5 {
                port :>> telemetryOutPort;
                part :>> logicalRadar {
                    port :>> trackOut;
                    perform action :>> radarSearchLogical {
                        action :>> scheduleWaveform;
                        action :>> extractTargetTracks;
                    }
                }
                part :>> trackCorrelator;
            }
        }
        package S5_Physical {
            private import S5_Logical::*;
            part def AESARadarHW_S5 {
                attribute measuredRangeKm : Real default := 198.0;
                port spaceWirePort;
            }
            part def MissionComputerLRU_S5 {
                part trackFusionSWPartition;
                part rtosHealthMonitorSW;
            }
            part def UAV_Physical_S5 {
                port rfLinkPort;
                part aesaRadarHW : AESARadarHW_S5;
                part primaryBatteryPack;
                part smartPDU;
                part liquidCoolingLoop;
                part missionComputer : MissionComputerLRU_S5;
            }
            part uavPhysical_S5 : UAV_Physical_S5;
            allocation s5PhysicalToLogicalAllocation allocate logical ::> uavLogical_S5 to physical ::> uavPhysical_S5 {
                allocation telemetryToPhysical allocate logical.telemetryOutPort to physical.rfLinkPort;
                allocation radarToPhysical allocate logical.logicalRadar to physical.aesaRadarHW;
                allocation fusionToPhysical allocate logical.trackCorrelator to physical.missionComputer.trackFusionSWPartition;
            }
        }
    }
    package S5_SystemRequirements {
        private import RequirementDerivation::*;
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import EnterpriseArchitectureModel::EA_Strategy::*;
        requirement def DerivedRadarRangeReq_S5 {
            subject radarSub;
            attribute achievedRangeKm : Real;
            require constraint {
                achievedRangeKm >= 185.0
            }
        }
        requirement <'S5-REQ-101'> sysRadarRangeReq_S5 : DerivedRadarRangeReq_S5;
        #eaDerive #derivation connection s5RangeDerivation {
            end #original ::> eaDetectionObj;
            end #derive ::> sysRadarRangeReq_S5;
        }
    }
    package S5_Combined_Bridge {
        private import SA_MappingExtensions::SA_MappingLibrary::*;
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import EnterpriseArchitectureModel::EA_Strategy::*;
        private import EnterpriseArchitectureModel::EA_Operational::*;
        private import EnterpriseArchitectureModel::EA_Resources::*;
        private import S5_SystemArchitecture::S5_Logical::*;
        private import S5_SystemArchitecture::S5_Physical::*;
        private import S5_SystemRequirements::*;
        #eaAllocate allocation uavSystemMapped allocate logical ::> uavLogical_S5 to resource ::> sarSoS.uavSystemResource {
            attribute :>> disposition := AllocationDispositionKind::MappedToEA;
            attribute :>> mappingRationale := "Primary SOI structural, port, and mission-task realization.";
            #eaAllocate allocation telemetryToResource allocate logical.telemetryOutPort to resource.telemetryOut;
            #eaAllocate allocation radarToResource allocate logical.logicalRadar to resource.radarResource;
            #eaAllocate allocation trackPortToResource allocate logical.logicalRadar.trackOut to resource.radarResource.sensorOut;
            #eaAllocate allocation fusionToResource allocate logical.trackCorrelator to resource.conceptualFusionNode;
            #eaAllocate allocation scanToResource allocate logical.logicalRadar.radarSearchLogical.extractTargetTracks
                    to resource.radarResource.radarSearch.scanSector;
        }
        #eaAllocate allocation batteryPowerUnmapped allocate uavPhysical_S5.primaryBatteryPack to saUnmappedDesignScope.powerAndElectricalInfrastructure {
            attribute :>> disposition := AllocationDispositionKind::UnmappedIntentionalSADesign;
            attribute :>> mappingRationale := "28V DC energy storage required by physical radar & avionics loads; out of UAF EA scope.";
        }
        #eaAllocate allocation pduPowerUnmapped allocate uavPhysical_S5.smartPDU to saUnmappedDesignScope.powerAndElectricalInfrastructure {
            attribute :>> disposition := AllocationDispositionKind::UnmappedIntentionalSADesign;
            attribute :>> mappingRationale := "Fault-isolated power switching & bus protection; SA-intrinsic electrical realization.";
        }
        allocation coolingLoopUnmapped : EA_Allocate allocate uavPhysical_S5.liquidCoolingLoop to saUnmappedDesignScope.thermalCoolingInfrastructure {
            attribute :>> disposition := AllocationDispositionKind::UnmappedIntentionalSADesign;
            attribute :>> mappingRationale := "Active AESA thermal dissipation loop; intentional SA physical addition (not scope drift).";
        }
        #eaAllocate allocation rtosMonitorUnmapped allocate uavPhysical_S5.missionComputer.rtosHealthMonitorSW to saUnmappedDesignScope.internalPlatformMiddleware {
            attribute :>> disposition := AllocationDispositionKind::UnmappedIntentionalSADesign;
            attribute :>> mappingRationale := "DO-178C partition health monitor; internal software architecture concern.";
        }
        #eaSatisfy satisfy requirement radarRangeSatisfaction ::> sysRadarRangeReq_S5 by uavLogical_S5.logicalRadar {
            attribute :>> achievedRangeKm = uavLogical_S5.logicalRadar.specRangeKm;
        }
        #eaSatisfy satisfy sysRadarRangeReq_S5 by uavPhysical_S5.aesaRadarHW {
            attribute :>> achievedRangeKm = uavPhysical_S5.aesaRadarHW.measuredRangeKm;
        }
        #eaRefine dependency S5_SystemClassifierRefine from UAV_Logical_S5 to MaritimeUAVResource;
    }
    package S5_Views {
        private import SA_MappingExtensions::SA_MappingLibrary::*;
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import SysML::*;
        private import DS_Styles::CoreStylesComponents::*;
        private import Predicates::*;
        private import KerMLStyles::*;
        private import ArchitectureStyleSheets::LayerPredicates::*;
        private import SA_MappingExtensions::*;
        private import SA_MappingLibrary::*;
        private import EnterpriseArchitectureModel::EA_Strategy::*;
        private import EnterpriseArchitectureModel::EA_Operational::*;
        private import EnterpriseArchitectureModel::EA_Resources::*;
        private import S5_SystemArchitecture::*;
        private import S5_Logical::*;
        private import S5_Physical::*;
        private import S5_SystemRequirements::*;
        private import S5_Combined_Bridge::*;
        part def 'S5 Complete Architecture Legend' :> StyleSheet {
            part 'EA Baseline Layers' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isMemberOfNamespace(element, (EnterpriseArchitectureModel::EA_Strategy.metadata, EnterpriseArchitectureModel::EA_Operational.metadata,
                                                      EnterpriseArchitectureModel::EA_Resources.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#FDE68A";
                    attribute :>> contentFillColor = "#FFFDF5";
                    attribute :>> compartmentFillColor = "#FFFDF5";
                    attribute :>> penColor = "#92400E";
                    attribute :>> lineWidth = 2;
                }
            }
            part '#eaAllocate Bridge Allocations' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isBridgeAllocation(element, (S5_SystemRequirements.metadata, S5_Combined_Bridge.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#E9D5FF";
                    attribute :>> penColor = "#7E22CE";
                    attribute :>> lineWidth = 2;
                }
            }
            part '#eaDerive Bridge Derivations' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isBridgeDerivation(element, (S5_SystemRequirements.metadata, S5_Combined_Bridge.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#FED7AA";
                    attribute :>> penColor = "#B45309";
                    attribute :>> lineWidth = 2;
                }
            }
            part '#eaSatisfy Bridge Satisfactions' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isBridgeSatisfaction(element, (S5_SystemRequirements.metadata, S5_Combined_Bridge.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#A7F3D0";
                    attribute :>> penColor = "#059669";
                    attribute :>> lineWidth = 2;
                }
            }
            part '#eaRefine Bridge Refinements' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isBridgeRefinement(element, (S5_SystemRequirements.metadata, S5_Combined_Bridge.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#C7D2FE";
                    attribute :>> penColor = "#4338CA";
                    attribute :>> lineWidth = 2;
                }
            }
            part 'Pure SysML v2 SA & Unmapped Scope' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isMemberOfNamespace(element, (S5_SystemArchitecture.metadata, SA_MappingLibrary.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#BFDBFE";
                    attribute :>> contentFillColor = "#F5FAFF";
                    attribute :>> compartmentFillColor = "#F5FAFF";
                    attribute :>> penColor = "#1D4ED8";
                    attribute :>> lineWidth = 2;
                }
            }
        }
        view s5_TopLevelTracesView : StandardViewDefinitions::gv {
            part : 'S5 Complete Architecture Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view EA_StrategyView : DiagramInterchange::NodeView {
                expose EnterpriseArchitectureModel::EA_Strategy;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 100;
                    attribute :>> width = 320;
                }
                view objView : DiagramInterchange::NodeView {
                    expose eaDetectionObj;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 296;
                    }
                }
            }
            view S5_RequirementsView : DiagramInterchange::NodeView {
                expose S5_SystemRequirements;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 650;
                    attribute :>> y = 0;
                    attribute :>> height = 100;
                    attribute :>> width = 380;
                }
                view reqView : DiagramInterchange::NodeView {
                    expose sysRadarRangeReq_S5;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 356;
                    }
                }
            }
            view EA_ResourcesView : DiagramInterchange::NodeView {
                expose EnterpriseArchitectureModel::EA_Resources;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 230;
                    attribute :>> height = 170;
                    attribute :>> width = 260;
                }
                view defView : DiagramInterchange::NodeView {
                    expose MaritimeUAVResource;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 39;
                        attribute :>> width = 236;
                    }
                }
                view uavView : DiagramInterchange::NodeView {
                    expose sarSoS::uavSystemResource;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 110;
                        attribute :>> height = 39;
                        attribute :>> width = 236;
                    }
                }
            }
            view S5_LogicalView : DiagramInterchange::NodeView {
                expose S5_Logical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 470;
                    attribute :>> y = 160;
                    attribute :>> height = 240;
                    attribute :>> width = 200;
                }
                view radarView : DiagramInterchange::NodeView {
                    expose uavLogical_S5::logicalRadar;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 39;
                        attribute :>> width = 176;
                    }
                }
                view defView : DiagramInterchange::NodeView {
                    expose UAV_Logical_S5;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 110;
                        attribute :>> height = 39;
                        attribute :>> width = 176;
                    }
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavLogical_S5;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 180;
                        attribute :>> height = 39;
                        attribute :>> width = 176;
                    }
                }
            }
            view S5_PhysicalView : DiagramInterchange::NodeView {
                expose S5_Physical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 930;
                    attribute :>> y = 300;
                    attribute :>> height = 100;
                    attribute :>> width = 208;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavPhysical_S5;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 39;
                        attribute :>> width = 184;
                    }
                }
            }
            view deriveView : DiagramInterchange::EdgeView {
                expose s5RangeDerivation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> EA_StrategyView::objView;
                ref view :>> targetView ::> S5_RequirementsView::reqView;
            }
            view satisfyView : DiagramInterchange::EdgeView {
                expose radarRangeSatisfaction;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::bottom;
                    attribute :>> xt = 90;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                    attribute :>> wayPoints = (94, 0);
                }
                ref view :>> sourceView ::> S5_LogicalView::radarView;
                ref view :>> targetView ::> S5_RequirementsView::reqView;
            }
            view refineView : DiagramInterchange::EdgeView {
                expose S5_SystemClassifierRefine;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> S5_LogicalView::defView;
                ref view :>> targetView ::> EA_ResourcesView::defView;
            }
            view eaAllocView : DiagramInterchange::EdgeView {
                expose uavSystemMapped;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> S5_LogicalView::uavView;
                ref view :>> targetView ::> EA_ResourcesView::uavView;
            }
            view saAllocView : DiagramInterchange::EdgeView {
                expose s5PhysicalToLogicalAllocation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> S5_LogicalView::uavView;
                ref view :>> targetView ::> S5_PhysicalView::uavView;
            }
        }
        view s5_EaToLogical_ItemsMappedView : StandardViewDefinitions::gv {
            part : 'S5 Complete Architecture Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view mappingView : DiagramInterchange::NodeView {
                expose uavSystemMapped;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 505;
                    attribute :>> width = 910;
                }
                view resourceEnd : DiagramInterchange::NodeView {
                    expose uavSystemMapped::resource;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 55;
                        attribute :>> height = 430;
                        attribute :>> width = 320;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose sarSoS::uavSystemResource::telemetryOut;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::right;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose sarSoS::uavSystemResource::conceptualFusionNode;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 12;
                            attribute :>> y = 125;
                            attribute :>> height = 39;
                            attribute :>> width = 290;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose sarSoS::uavSystemResource::radarResource;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 12;
                            attribute :>> y = 190;
                            attribute :>> height = 225;
                            attribute :>> width = 290;
                        }
                        view trackView : DiagramInterchange::NodeView {
                            expose sarSoS::uavSystemResource::radarResource::sensorOut;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::right;
                                attribute :>> yc = 75;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose sarSoS::uavSystemResource::radarResource::radarSearch;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 12;
                                attribute :>> y = 120;
                                attribute :>> height = 92;
                                attribute :>> width = 250;
                            }
                            view scanView : DiagramInterchange::NodeView {
                                expose sarSoS::uavSystemResource::radarResource::radarSearch::scanSector;
                                render DiagramInterchange::asRegularNode {
                                    attribute :>> x = 12;
                                    attribute :>> y = 44;
                                    attribute :>> height = 39;
                                    attribute :>> width = 200;
                                }
                            }
                        }
                    }
                }
                view logicalEnd : DiagramInterchange::NodeView {
                    expose uavSystemMapped::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 650;
                        attribute :>> y = 55;
                        attribute :>> height = 430;
                        attribute :>> width = 240;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::telemetryOutPort;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::left;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::trackCorrelator;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 125;
                            attribute :>> height = 39;
                            attribute :>> width = 205;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 190;
                            attribute :>> height = 225;
                            attribute :>> width = 205;
                        }
                        view trackView : DiagramInterchange::NodeView {
                            expose uavLogical_S5::logicalRadar::trackOut;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::left;
                                attribute :>> yc = 75;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose uavLogical_S5::logicalRadar::radarSearchLogical;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 20;
                                attribute :>> y = 120;
                                attribute :>> height = 92;
                                attribute :>> width = 172;
                            }
                            view scanView : DiagramInterchange::NodeView {
                                expose uavLogical_S5::logicalRadar::radarSearchLogical::extractTargetTracks;
                                render DiagramInterchange::asRegularNode {
                                    attribute :>> x = 12;
                                    attribute :>> y = 44;
                                    attribute :>> height = 39;
                                    attribute :>> width = 148;
                                }
                            }
                        }
                    }
                }
            }
            view telemetryAllocView : DiagramInterchange::EdgeView {
                expose uavSystemMapped::telemetryToResource;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 7.5;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 7.5;
                    attribute :>> wayPoints = ((((-14, 0), 0, 34), -267, 0), 0, -34);
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::telemetryView;
                ref view :>> targetView ::> mappingView::resourceEnd::telemetryView;
            }
            view fusionAllocView : DiagramInterchange::EdgeView {
                expose uavSystemMapped::fusionToResource;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::fusionView;
                ref view :>> targetView ::> mappingView::resourceEnd::fusionView;
            }
            view radarAllocView : DiagramInterchange::EdgeView {
                expose uavSystemMapped::radarToResource;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView;
                ref view :>> targetView ::> mappingView::resourceEnd::radarView;
            }
            view trackAllocView : DiagramInterchange::EdgeView {
                expose uavSystemMapped::trackPortToResource;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 7.5;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 7.5;
                    attribute :>> wayPoints = ((((-14, 0), 0, 34), -305, 0), 0, -34);
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView::trackView;
                ref view :>> targetView ::> mappingView::resourceEnd::radarView::trackView;
            }
            view scanAllocView : DiagramInterchange::EdgeView {
                expose uavSystemMapped::scanToResource;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView::searchView::scanView;
                ref view :>> targetView ::> mappingView::resourceEnd::radarView::searchView::scanView;
            }
        }
        view s5_LogicalToPhysical_ItemsMappedView : StandardViewDefinitions::gv {
            part : 'S5 Complete Architecture Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view mappingView : DiagramInterchange::NodeView {
                expose s5PhysicalToLogicalAllocation;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 355;
                    attribute :>> width = 815;
                }
                view logicalEnd : DiagramInterchange::NodeView {
                    expose s5PhysicalToLogicalAllocation::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 55;
                        attribute :>> height = 280;
                        attribute :>> width = 270;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::telemetryOutPort;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::right;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 15;
                            attribute :>> y = 125;
                            attribute :>> height = 39;
                            attribute :>> width = 235;
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::trackCorrelator;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 15;
                            attribute :>> y = 223;
                            attribute :>> height = 39;
                            attribute :>> width = 235;
                        }
                    }
                }
                view physicalEnd : DiagramInterchange::NodeView {
                    expose s5PhysicalToLogicalAllocation::physical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 520;
                        attribute :>> y = 55;
                        attribute :>> height = 280;
                        attribute :>> width = 275;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose uavPhysical_S5::rfLinkPort;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::left;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavPhysical_S5::aesaRadarHW;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 15;
                            attribute :>> y = 125;
                            attribute :>> height = 39;
                            attribute :>> width = 245;
                        }
                    }
                    view computerView : DiagramInterchange::NodeView {
                        expose uavPhysical_S5::missionComputer;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 15;
                            attribute :>> y = 174;
                            attribute :>> height = 98;
                            attribute :>> width = 245;
                        }
                        view fusionView : DiagramInterchange::NodeView {
                            expose uavPhysical_S5::missionComputer::trackFusionSWPartition;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 10;
                                attribute :>> y = 49;
                                attribute :>> height = 39;
                                attribute :>> width = 208;
                            }
                        }
                    }
                }
            }
            view scopeView : DiagramInterchange::NodeView {
                expose saUnmappedDesignScope;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 385;
                    attribute :>> height = 320;
                    attribute :>> width = 310;
                }
                view middlewareView : DiagramInterchange::NodeView {
                    expose saUnmappedDesignScope::internalPlatformMiddleware;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 96;
                        attribute :>> height = 39;
                        attribute :>> width = 280;
                    }
                }
                view powerView : DiagramInterchange::NodeView {
                    expose saUnmappedDesignScope::powerAndElectricalInfrastructure;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 154;
                        attribute :>> height = 90;
                        attribute :>> width = 280;
                    }
                }
                view thermalView : DiagramInterchange::NodeView {
                    expose saUnmappedDesignScope::thermalCoolingInfrastructure;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 262;
                        attribute :>> height = 39;
                        attribute :>> width = 280;
                    }
                }
            }
            view physicalPartsView : DiagramInterchange::NodeView {
                expose uavPhysical_S5;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 535;
                    attribute :>> y = 385;
                    attribute :>> height = 320;
                    attribute :>> width = 280;
                }
                view computerView : DiagramInterchange::NodeView {
                    expose uavPhysical_S5::missionComputer;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 44;
                        attribute :>> height = 98;
                        attribute :>> width = 250;
                    }
                    view rtosView : DiagramInterchange::NodeView {
                        expose uavPhysical_S5::missionComputer::rtosHealthMonitorSW;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 10;
                            attribute :>> y = 49;
                            attribute :>> height = 39;
                            attribute :>> width = 228;
                        }
                    }
                }
                view batteryView : DiagramInterchange::NodeView {
                    expose uavPhysical_S5::primaryBatteryPack;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 154;
                        attribute :>> height = 39;
                        attribute :>> width = 250;
                    }
                }
                view pduView : DiagramInterchange::NodeView {
                    expose uavPhysical_S5::smartPDU;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 205;
                        attribute :>> height = 39;
                        attribute :>> width = 250;
                    }
                }
                view coolingView : DiagramInterchange::NodeView {
                    expose uavPhysical_S5::liquidCoolingLoop;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 15;
                        attribute :>> y = 262;
                        attribute :>> height = 39;
                        attribute :>> width = 250;
                    }
                }
            }
            view telemetryAllocView : DiagramInterchange::EdgeView {
                expose s5PhysicalToLogicalAllocation::telemetryToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 7.5;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 7.5;
                    attribute :>> wayPoints = ((((14, 0), 0, 34), 187, 0), 0, -34);
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::telemetryView;
                ref view :>> targetView ::> mappingView::physicalEnd::telemetryView;
            }
            view radarAllocView : DiagramInterchange::EdgeView {
                expose s5PhysicalToLogicalAllocation::radarToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView;
                ref view :>> targetView ::> mappingView::physicalEnd::radarView;
            }
            view fusionAllocView : DiagramInterchange::EdgeView {
                expose s5PhysicalToLogicalAllocation::fusionToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::fusionView;
                ref view :>> targetView ::> mappingView::physicalEnd::computerView::fusionView;
            }
            view middlewareAllocView : DiagramInterchange::EdgeView {
                expose rtosMonitorUnmapped;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> physicalPartsView::computerView::rtosView;
                ref view :>> targetView ::> scopeView::middlewareView;
            }
            view batteryAllocView : DiagramInterchange::EdgeView {
                expose batteryPowerUnmapped;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> physicalPartsView::batteryView;
                ref view :>> targetView ::> scopeView::powerView;
            }
            view pduAllocView : DiagramInterchange::EdgeView {
                expose pduPowerUnmapped;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 70;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> physicalPartsView::pduView;
                ref view :>> targetView ::> scopeView::powerView;
            }
            view coolingAllocView : DiagramInterchange::EdgeView {
                expose coolingLoopUnmapped;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> physicalPartsView::coolingView;
                ref view :>> targetView ::> scopeView::thermalView;
            }
        }
        view s5_CombinedGapAndImpactTableView {
            doc /* Solution 5 gap & impact table using root-qualified 'EA to SA Allocation' filter (OI-04). */
            expose S5_Combined_Bridge::**;
            filter istype EA_Allocate | istype ConnectionUsage | istype SatisfyRequirementUsage | istype Dependency;
            render Views::asElementTable;
        }
        view s5_CombinedArchitectureSimplifiedView : StandardViewDefinitions::gv {
            doc /* Solution 5 complete map: Mapped + Un-Mapped 'EA to SA Allocation' + #derivation. */
            part : 'S5 Complete Architecture Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            expose 'S5 Complete Architecture Legend';
            /* Expose S5_SystemArchitecture::** & S5_SystemRequirements::** recursively so internal * Physical->Logical allocations, classifier Dependency endpoints, & #derivation ends all connect */
            expose eaDetectionObj::**;
            expose sarMission::**;
            expose MaritimeUAVResource;
            expose sarSoS::**;
            expose saUnmappedDesignScope::**;
            expose S5_SystemRequirements::**;
            expose S5_SystemArchitecture::**;
            expose S5_Combined_Bridge::**;
            filter istype PartDefinition | istype PartUsage | istype PortUsage | istype ActionUsage | istype RequirementUsage | istype SatisfyRequirementUsage | istype
                    ConnectionUsage | istype AllocationUsage | istype Dependency | hastype Connector | hastype Specialization | hastype FeatureMembership |
                            Element::declaredName == "S5 Complete Architecture Legend";

            filter not (istype MetadataUsage);
            filter not Element::isLibraryElement;
            render Views::asInterconnectionDiagram;
            view 'S5 Complete Architecture LegendView' : DiagramInterchange::NodeView {
                expose 'S5 Complete Architecture Legend';
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 406;
                    attribute :>> y = 119;
                    attribute :>> height = 164;
                    attribute :>> width = 223;
                }
            }
            view S5_PhysicalView : DiagramInterchange::NodeView {
                expose S5_Physical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 1267;
                    attribute :>> y = 504;
                    attribute :>> height = 342;
                    attribute :>> width = 419;
                }
                view uavPhysical_S5View : DiagramInterchange::NodeView {
                    expose uavPhysical_S5;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 17;
                        attribute :>> y = 35;
                        attribute :>> height = 297;
                        attribute :>> width = 382;
                    }
                    view aesaRadarHWView : DiagramInterchange::NodeView {
                        expose aesaRadarHW;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 18;
                            attribute :>> y = 49;
                            attribute :>> height = 39;
                            attribute :>> width = 190;
                        }
                    }
                    view missionComputerView : DiagramInterchange::NodeView {
                        expose missionComputer;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 18;
                            attribute :>> y = 182;
                            attribute :>> height = 39;
                            attribute :>> width = 243;
                        }
                    }
                    view smartPDUView : DiagramInterchange::NodeView {
                        expose smartPDU;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 165;
                            attribute :>> y = 245;
                            attribute :>> height = 39;
                            attribute :>> width = 69;
                        }
                    }
                    view primaryBatteryPackView : DiagramInterchange::NodeView {
                        expose primaryBatteryPack;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 18;
                            attribute :>> y = 245;
                            attribute :>> height = 39;
                            attribute :>> width = 119;
                        }
                    }
                    view liquidCoolingLoopView : DiagramInterchange::NodeView {
                        expose liquidCoolingLoop;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 18;
                            attribute :>> y = 119;
                            attribute :>> height = 39;
                            attribute :>> width = 106;
                        }
                    }
                }
            }
            view S5_LogicalView : DiagramInterchange::NodeView {
                expose S5_Logical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 1257;
                    attribute :>> y = 42;
                    attribute :>> height = 443;
                    attribute :>> width = 288;
                }
                view uavLogical_S5View : DiagramInterchange::NodeView {
                    expose uavLogical_S5;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 17;
                        attribute :>> y = 49;
                        attribute :>> height = 374;
                        attribute :>> width = 243;
                    }
                    view unnamedView : DiagramInterchange::NodeView {
                        expose uavLogical_S5::trackCorrelator;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 55;
                            attribute :>> y = 315;
                            attribute :>> height = 39;
                            attribute :>> width = 107;
                        }
                    }
                    view unnamedView1 : DiagramInterchange::NodeView {
                        expose uavLogical_S5::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 17;
                            attribute :>> y = 70;
                            attribute :>> height = 226;
                            attribute :>> width = 206;
                        }
                        view unnamedView2 : DiagramInterchange::NodeView {
                            expose uavLogical_S5::logicalRadar::radarSearchLogical;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 17;
                                attribute :>> y = 49;
                                attribute :>> height = 157;
                                attribute :>> width = 169;
                            }
                            view unnamedView3 : DiagramInterchange::NodeView {
                                expose uavLogical_S5::logicalRadar::radarSearchLogical::extractTargetTracks;
                                render DiagramInterchange::asRegularNode {
                                    attribute :>> x = 14;
                                    attribute :>> y = 98;
                                    attribute :>> height = 39;
                                    attribute :>> width = 135;
                                }
                            }
                            view unnamedView4 : DiagramInterchange::NodeView {
                                expose uavLogical_S5::logicalRadar::radarSearchLogical::scheduleWaveform;
                                render DiagramInterchange::asRegularNode {
                                    attribute :>> x = 14;
                                    attribute :>> y = 49;
                                    attribute :>> height = 39;
                                    attribute :>> width = 128;
                                }
                            }
                            view unnamedView17 : DiagramInterchange::EdgeView {
                                expose scanToResource;
                                render DiagramInterchange::asEdge {
                                    attribute :>> targetOnBorder = sourceOnBorder::bottom;
                                    attribute :>> xt = 78;
                                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                                    attribute :>> ys = 18;
                                    attribute :>> wayPoints = ((-107, 0), (0, 493), -1036, 0);
                                }
                                ref view :>> sourceView ::> unnamedView3;
                                ref view :>> targetView ::> unnamedView27::targetView::radarSearchView::scanSectorView;
                            }
                            view unnamedView25 : DiagramInterchange::EdgeView {
                                expose __unnamed24;
                                render DiagramInterchange::asEdge {
                                    attribute :>> targetOnBorder = sourceOnBorder::top;
                                    attribute :>> xt = 63;
                                    attribute :>> sourceOnBorder = sourceOnBorder::bottom;
                                    attribute :>> xs = 63;
                                }
                                ref view :>> sourceView ::> unnamedView4;
                                ref view :>> targetView ::> unnamedView3;
                            }
                        }
                        view unnamedView5 : DiagramInterchange::NodeView {
                            expose uavLogical_S5::logicalRadar::trackOut;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::left;
                                attribute :>> yc = 98;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                        view unnamedView28 : DiagramInterchange::EdgeView {
                            expose trackPortToResource;
                            render DiagramInterchange::asEdge {
                                attribute :>> targetOnBorder = sourceOnBorder::right;
                                attribute :>> yt = 7;
                                attribute :>> sourceOnBorder = sourceOnBorder::left;
                                attribute :>> ys = 4;
                                attribute :>> wayPoints = ((-552, 0), 0, 381);
                            }
                            ref view :>> sourceView ::> unnamedView5;
                            ref view :>> targetView ::> unnamedView27::targetView::sensorOutView;
                        }
                    }
                    view unnamedView6 : DiagramInterchange::NodeView {
                        expose uavLogical_S5::telemetryOutPort;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::left;
                            attribute :>> yc = 112;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view unnamedView18 : DiagramInterchange::EdgeView {
                        expose telemetryToResource;
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::right;
                            attribute :>> yt = 7;
                            attribute :>> sourceOnBorder = sourceOnBorder::left;
                            attribute :>> ys = 4;
                            attribute :>> wayPoints = ((-52, 0), 0, 493);
                        }
                        ref view :>> sourceView ::> unnamedView6;
                        ref view :>> targetView ::> uavSystemMappedView1::targetView::telemetryOutView;
                    }
                    view unnamedView20 : DiagramInterchange::EdgeView {
                        expose radarToPhysical;
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::top;
                            attribute :>> xt = 4;
                            attribute :>> sourceOnBorder = sourceOnBorder::bottom;
                            attribute :>> xs = 15;
                        }
                        ref view :>> sourceView ::> unnamedView1;
                        ref view :>> targetView ::> S5_PhysicalView::uavPhysical_S5View::aesaRadarHWView;
                    }
                    view unnamedView26 : DiagramInterchange::EdgeView {
                        expose fusionToPhysical;
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::top;
                            attribute :>> xt = 214;
                            attribute :>> sourceOnBorder = sourceOnBorder::right;
                            attribute :>> ys = 18;
                            attribute :>> wayPoints = (80, 0);
                        }
                        ref view :>> sourceView ::> unnamedView;
                        ref view :>> targetView ::> S5_PhysicalView::uavPhysical_S5View::missionComputerView;
                    }
                    view unnamedView27 : DiagramInterchange::EdgeView {
                        expose radarToResource;
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::right;
                            attribute :>> yt = 168;
                            attribute :>> sourceOnBorder = sourceOnBorder::left;
                            attribute :>> ys = 203;
                            attribute :>> wayPoints = ((-76, 0), 0, 427);
                        }
                        ref view :>> sourceView ::> unnamedView1;
                        ref view :>> targetView ::> uavSystemMappedView1::targetView::radarResourceView;
                    }
                    view unnamedView29 : DiagramInterchange::EdgeView {
                        expose fusionToResource;
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::right;
                            attribute :>> yt = 18;
                            attribute :>> sourceOnBorder = sourceOnBorder::left;
                            attribute :>> ys = 18;
                            attribute :>> wayPoints = ((-114, 0), (0, -119), (-483, 0), 0, 287);
                        }
                        ref view :>> sourceView ::> unnamedView;
                        ref view :>> targetView ::> uavSystemMappedView1::targetView::conceptualFusionNodeView;
                    }
                }
                view uavSystemMappedView1 : DiagramInterchange::EdgeView {
                    expose uavSystemMapped;
                    render DiagramInterchange::asEdge {
                        attribute :>> targetOnBorder = sourceOnBorder::right;
                        attribute :>> yt = 235;
                        attribute :>> sourceOnBorder = sourceOnBorder::left;
                        attribute :>> ys = 350;
                        attribute :>> wayPoints = ((-59, 0), 0, 319);
                    }
                    ref view :>> sourceView ::> uavLogical_S5View;
                    ref view :>> targetView ::> EA_ResourcesView::sarSoSView::uavSystemResourceView;
                }
            }
            view EA_ResourcesView : DiagramInterchange::NodeView {
                expose EnterpriseArchitectureModel::EA_Resources;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 28;
                    attribute :>> y = 378;
                    attribute :>> height = 521;
                    attribute :>> width = 590;
                }
                view sarSoSView : DiagramInterchange::NodeView {
                    expose sarSoS;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 21;
                        attribute :>> y = 49;
                        attribute :>> height = 452;
                        attribute :>> width = 549;
                    }
                    view sarMissionView : DiagramInterchange::NodeView {
                        expose sarMission;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 294;
                            attribute :>> y = 49;
                            attribute :>> height = 39;
                            attribute :>> width = 70;
                        }
                    }
                    view uavSystemResourceView : DiagramInterchange::NodeView {
                        expose uavSystemResource;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 14;
                            attribute :>> y = 98;
                            attribute :>> height = 334;
                            attribute :>> width = 508;
                        }
                        view radarResourceView : DiagramInterchange::NodeView {
                            expose radarResource;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 17;
                                attribute :>> y = 98;
                                attribute :>> height = 216;
                                attribute :>> width = 464;
                            }
                            view radarSearchView : DiagramInterchange::NodeView {
                                expose radarSearch;
                                render DiagramInterchange::asRegularNode {
                                    attribute :>> x = 11;
                                    attribute :>> y = 49;
                                    attribute :>> height = 126;
                                    attribute :>> width = 429;
                                }
                                view transmitTrackView : DiagramInterchange::NodeView {
                                    expose ExecuteRadarSearchThread::transmitTrack;
                                    render DiagramInterchange::asRegularNode {
                                        attribute :>> x = 241;
                                        attribute :>> y = 56;
                                        attribute :>> height = 50;
                                        attribute :>> width = 153;
                                    }
                                    view unnamedView7 : DiagramInterchange::NodeView {
                                        expose ExecuteRadarSearchThread::transmitTrack::outPins;
                                        render DiagramInterchange::asBorderNode {
                                            attribute :>> onBorder = onBorder::right;
                                            attribute :>> yc = 37;
                                            attribute :>> height = 15;
                                            attribute :>> width = 15;
                                        }
                                    }
                                    view trackInDataView : DiagramInterchange::NodeView {
                                        expose ExecuteRadarSearchThread::transmitTrack::trackInData;
                                        render DiagramInterchange::asBorderNode {
                                            attribute :>> onBorder = onBorder::left;
                                            attribute :>> yc = 17;
                                            attribute :>> height = 15;
                                            attribute :>> width = 15;
                                        }
                                    }
                                }
                                view scanSectorView : DiagramInterchange::NodeView {
                                    expose ExecuteRadarSearchThread::scanSector;
                                    render DiagramInterchange::asRegularNode {
                                        attribute :>> x = 10;
                                        attribute :>> y = 63;
                                        attribute :>> height = 39;
                                        attribute :>> width = 153;
                                    }
                                }
                            }
                            view sensorOutView : DiagramInterchange::NodeView {
                                expose sensorOut;
                                render DiagramInterchange::asBorderNode {
                                    attribute :>> onBorder = onBorder::right;
                                    attribute :>> yc = 14;
                                    attribute :>> height = 15;
                                    attribute :>> width = 15;
                                }
                            }
                        }
                        view conceptualFusionNodeView : DiagramInterchange::NodeView {
                            expose conceptualFusionNode;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 94;
                                attribute :>> y = 49;
                                attribute :>> height = 39;
                                attribute :>> width = 283;
                            }
                        }
                        view telemetryOutView : DiagramInterchange::NodeView {
                            expose telemetryOut;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::right;
                                attribute :>> yc = 168;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                    }
                }
            }
            view uavSystemMappedView : DiagramInterchange::NodeView {
                expose uavSystemMapped;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 1120;
                    attribute :>> y = 1603;
                    attribute :>> height = 371;
                    attribute :>> width = 679;
                }
                view unnamedView8 : DiagramInterchange::NodeView {
                    expose uavSystemMapped::resource;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 21;
                        attribute :>> y = 133;
                        attribute :>> height = 224;
                        attribute :>> width = 314;
                    }
                    view radarResourceView1 : DiagramInterchange::NodeView {
                        expose radarResource;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 21;
                            attribute :>> y = 175;
                            attribute :>> height = 39;
                            attribute :>> width = 176;
                        }
                    }
                    view optionalRelayPodView : DiagramInterchange::NodeView {
                        expose optionalRelayPod;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 21;
                            attribute :>> y = 112;
                            attribute :>> height = 39;
                            attribute :>> width = 247;
                        }
                    }
                    view conceptualFusionNodeView1 : DiagramInterchange::NodeView {
                        expose conceptualFusionNode;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 21;
                            attribute :>> y = 49;
                            attribute :>> height = 39;
                            attribute :>> width = 283;
                        }
                    }
                }
                view unnamedView9 : DiagramInterchange::NodeView {
                    expose uavSystemMapped::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 462;
                        attribute :>> y = 105;
                        attribute :>> height = 161;
                        attribute :>> width = 143;
                    }
                    view unnamedView10 : DiagramInterchange::NodeView {
                        expose uavLogical_S5::trackCorrelator;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 21;
                            attribute :>> y = 112;
                            attribute :>> height = 39;
                            attribute :>> width = 112;
                        }
                    }
                    view unnamedView11 : DiagramInterchange::NodeView {
                        expose uavLogical_S5::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 21;
                            attribute :>> y = 49;
                            attribute :>> height = 39;
                            attribute :>> width = 98;
                        }
                    }
                    view unnamedView12 : DiagramInterchange::NodeView {
                        expose uavLogical_S5::telemetryOutPort;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::left;
                            attribute :>> yc = 17;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                }
            }
            view uavLogical_S5View1 : DiagramInterchange::NodeView {
                expose uavLogical_S5;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 1764;
                    attribute :>> y = 1267;
                    attribute :>> height = 39;
                    attribute :>> width = 174;
                }
            }
        }
    }
}
