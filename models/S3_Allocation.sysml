package S3_Allocation {
    package S3_SystemArchitecture {
        package S3_Logical {
            port def LogicalTrackPort;
            action def LogicalSearchAction {
                action emitWaveform;
                action processEchoes;
                succession __unnamed11 first emitWaveform then processEchoes;
            }
            part def LogicalRadarSub_S3 {
                port trackPortOut : LogicalTrackPort;
                perform action radarSearchLogical : LogicalSearchAction;
            }
            part def LogicalCorrelatorSub_S3 {
                perform action correlateTracksLogical;
            }
            part def UAV_Logical_S3 {
                port telemetryPortOut : LogicalTrackPort;
                part radarLogicalSub : LogicalRadarSub_S3;
                part trackCorrelatorSub : LogicalCorrelatorSub_S3;
            }
            part uavLogical_S3 : UAV_Logical_S3 {
                port :>> telemetryPortOut;
                part :>> radarLogicalSub {
                    port :>> trackPortOut;
                    perform action :>> radarSearchLogical {
                        action :>> emitWaveform;
                        action :>> processEchoes;
                    }
                }
                part :>> trackCorrelatorSub;
            }
        }
        package S3_Physical {
            private import S3_Logical::*;
            part def AESARadarLRU_S3 {
                port ethTrackPort;
            }
            part def MissionComputerLRU_S3 {
                part trackFusionSWPartition;
            }
            part def UAV_Physical_S3 {
                port rfTelemetryLinkPort;
                part aesaRadarLRU : AESARadarLRU_S3;
                part missionComputerLRU : MissionComputerLRU_S3;
            }
            part uavPhysical_S3 : UAV_Physical_S3 {
                port :>> rfTelemetryLinkPort;
                part :>> aesaRadarLRU {
                    port :>> ethTrackPort;
                }
                part :>> missionComputerLRU {
                    part :>> trackFusionSWPartition;
                }
            }
            allocation saPhysicalToLogicalAllocation allocate logical ::> uavLogical_S3 to physical ::> uavPhysical_S3 {
                allocation telemetryToPhysical allocate logical.telemetryPortOut to physical.rfTelemetryLinkPort;
                allocation radarToPhysical allocate logical.radarLogicalSub to physical.aesaRadarLRU;
                allocation trackPortToPhysical allocate logical.radarLogicalSub.trackPortOut to physical.aesaRadarLRU.ethTrackPort;
                allocation fusionToPhysical allocate logical.trackCorrelatorSub to physical.missionComputerLRU.trackFusionSWPartition;
            }
        }
    }
    package S3_EA_SA_Mappings {
        private import SA_MappingExtensions::SA_MappingLibrary::*;
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import EnterpriseArchitectureModel::EA_Strategy::*;
        private import EnterpriseArchitectureModel::EA_Operational::*;
        private import EnterpriseArchitectureModel::EA_Resources::*;
        private import S3_SystemArchitecture::S3_Logical::*;
        #eaAllocate allocation uavSystemAllocation allocate logical ::> uavLogical_S3 to resource ::> sarSoS.uavSystemResource {
            #eaAllocate allocation telemetryToResource allocate logical.telemetryPortOut to resource.telemetryOut;
            #eaAllocate allocation radarToResource allocate logical.radarLogicalSub to resource.radarResource;
            #eaAllocate allocation trackPortToResource allocate logical.radarLogicalSub.trackPortOut to resource.radarResource.sensorOut;
            #eaAllocate allocation fusionToResource allocate logical.trackCorrelatorSub to resource.conceptualFusionNode;
            #eaAllocate allocation searchToResource allocate logical.radarLogicalSub.radarSearchLogical to resource.radarResource.radarSearch;
            #eaAllocate allocation scanToResource allocate logical.radarLogicalSub.radarSearchLogical.processEchoes
                    to resource.radarResource.radarSearch.scanSector;
        }
        #eaRefine dependency SystemClassifierRefine from UAV_Logical_S3 to MaritimeUAVResource;
    }
    package S3_Views {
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
        private import S3_SystemArchitecture::*;
        private import S3_Logical::*;
        private import S3_Physical::*;
        private import S3_EA_SA_Mappings::*;
        part def 'S3 Allocation Layer Legend' :> StyleSheet {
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
            part '#eaRefine Bridge Refinements' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isBridgeRefinement(element, S3_EA_SA_Mappings.metadata)
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#C7D2FE";
                    attribute :>> penColor = "#4338CA";
                    attribute :>> lineWidth = 2;
                }
            }
            part 'Pure SysML v2 SA Layers' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isMemberOfNamespace(element, S3_SystemArchitecture.metadata)
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#BFDBFE";
                    attribute :>> contentFillColor = "#F5FAFF";
                    attribute :>> compartmentFillColor = "#F5FAFF";
                    attribute :>> penColor = "#1D4ED8";
                    attribute :>> lineWidth = 2;
                }
                part '#eaAllocate Bridge Allocations' :> rule {
                    part :>> condition : FreeFormCondition {
                        calc :>> test {
                            isBridgeAllocation(element, S3_EA_SA_Mappings.metadata)
                        }
                    }
                    part :>> style : ShapeStyle {
                        attribute :>> fillColor = "#E9D5FF";
                        attribute :>> penColor = "#7E22CE";
                        attribute :>> lineWidth = 2;
                    }
                }
            }
        }
        view s3_TopLevelTracesView : StandardViewDefinitions::gv {
            part : 'S3 Allocation Layer Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view EA_ResourcesView : DiagramInterchange::NodeView {
                expose EnterpriseArchitectureModel::EA_Resources;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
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
            view S3_LogicalView : DiagramInterchange::NodeView {
                expose S3_Logical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 470;
                    attribute :>> y = 0;
                    attribute :>> height = 170;
                    attribute :>> width = 200;
                }
                view defView : DiagramInterchange::NodeView {
                    expose UAV_Logical_S3;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 39;
                        attribute :>> width = 176;
                    }
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavLogical_S3;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 110;
                        attribute :>> height = 39;
                        attribute :>> width = 176;
                    }
                }
            }
            view S3_PhysicalView : DiagramInterchange::NodeView {
                expose S3_Physical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 930;
                    attribute :>> y = 0;
                    attribute :>> height = 170;
                    attribute :>> width = 208;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavPhysical_S3;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 110;
                        attribute :>> height = 39;
                        attribute :>> width = 184;
                    }
                }
            }
            view refineView : DiagramInterchange::EdgeView {
                expose SystemClassifierRefine;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> S3_LogicalView::defView;
                ref view :>> targetView ::> EA_ResourcesView::defView;
            }
            view eaAllocView : DiagramInterchange::EdgeView {
                expose uavSystemAllocation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> S3_LogicalView::uavView;
                ref view :>> targetView ::> EA_ResourcesView::uavView;
            }
            view saAllocView : DiagramInterchange::EdgeView {
                expose saPhysicalToLogicalAllocation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> S3_LogicalView::uavView;
                ref view :>> targetView ::> S3_PhysicalView::uavView;
            }
        }
        view s3_EaToLogical_ItemsMappedView : StandardViewDefinitions::gv {
            part : 'S3 Allocation Layer Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view mappingView : DiagramInterchange::NodeView {
                expose uavSystemAllocation;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 505;
                    attribute :>> width = 910;
                }
                view resourceEnd : DiagramInterchange::NodeView {
                    expose uavSystemAllocation::resource;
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
                    expose uavSystemAllocation::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 650;
                        attribute :>> y = 55;
                        attribute :>> height = 430;
                        attribute :>> width = 240;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose uavLogical_S3::telemetryPortOut;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::left;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavLogical_S3::trackCorrelatorSub;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 125;
                            attribute :>> height = 39;
                            attribute :>> width = 205;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical_S3::radarLogicalSub;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 190;
                            attribute :>> height = 225;
                            attribute :>> width = 205;
                        }
                        view trackView : DiagramInterchange::NodeView {
                            expose uavLogical_S3::radarLogicalSub::trackPortOut;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::left;
                                attribute :>> yc = 75;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose uavLogical_S3::radarLogicalSub::radarSearchLogical;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 20;
                                attribute :>> y = 120;
                                attribute :>> height = 92;
                                attribute :>> width = 172;
                            }
                            view scanView : DiagramInterchange::NodeView {
                                expose uavLogical_S3::radarLogicalSub::radarSearchLogical::processEchoes;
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
                expose uavSystemAllocation::telemetryToResource;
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
                expose uavSystemAllocation::fusionToResource;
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
                expose uavSystemAllocation::radarToResource;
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
                expose uavSystemAllocation::trackPortToResource;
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
            view searchAllocView : DiagramInterchange::EdgeView {
                expose uavSystemAllocation::searchToResource;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView::searchView;
                ref view :>> targetView ::> mappingView::resourceEnd::radarView::searchView;
            }
            view scanAllocView : DiagramInterchange::EdgeView {
                expose uavSystemAllocation::scanToResource;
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
        view s3_LogicalToPhysical_ItemsMappedView : StandardViewDefinitions::gv {
            part : 'S3 Allocation Layer Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view mappingView : DiagramInterchange::NodeView {
                expose saPhysicalToLogicalAllocation;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 410;
                    attribute :>> width = 835;
                }
                view logicalEnd : DiagramInterchange::NodeView {
                    expose saPhysicalToLogicalAllocation::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 55;
                        attribute :>> height = 335;
                        attribute :>> width = 245;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose uavLogical_S3::telemetryPortOut;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::right;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical_S3::radarLogicalSub;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 15;
                            attribute :>> y = 130;
                            attribute :>> height = 85;
                            attribute :>> width = 205;
                        }
                        view trackView : DiagramInterchange::NodeView {
                            expose uavLogical_S3::radarLogicalSub::trackPortOut;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::right;
                                attribute :>> yc = 60;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavLogical_S3::trackCorrelatorSub;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 15;
                            attribute :>> y = 278;
                            attribute :>> height = 39;
                            attribute :>> width = 205;
                        }
                    }
                }
                view physicalEnd : DiagramInterchange::NodeView {
                    expose saPhysicalToLogicalAllocation::physical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 565;
                        attribute :>> y = 55;
                        attribute :>> height = 335;
                        attribute :>> width = 250;
                    }
                    view telemetryView : DiagramInterchange::NodeView {
                        expose uavPhysical_S3::rfTelemetryLinkPort;
                        render DiagramInterchange::asBorderNode {
                            attribute :>> onBorder = onBorder::left;
                            attribute :>> yc = 75;
                            attribute :>> height = 15;
                            attribute :>> width = 15;
                        }
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavPhysical_S3::aesaRadarLRU;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 130;
                            attribute :>> height = 85;
                            attribute :>> width = 210;
                        }
                        view trackView : DiagramInterchange::NodeView {
                            expose uavPhysical_S3::aesaRadarLRU::ethTrackPort;
                            render DiagramInterchange::asBorderNode {
                                attribute :>> onBorder = onBorder::left;
                                attribute :>> yc = 60;
                                attribute :>> height = 15;
                                attribute :>> width = 15;
                            }
                        }
                    }
                    view computerView : DiagramInterchange::NodeView {
                        expose uavPhysical_S3::missionComputerLRU;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 230;
                            attribute :>> height = 95;
                            attribute :>> width = 210;
                        }
                        view fusionView : DiagramInterchange::NodeView {
                            expose uavPhysical_S3::missionComputerLRU::trackFusionSWPartition;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 10;
                                attribute :>> y = 48;
                                attribute :>> height = 39;
                                attribute :>> width = 185;
                            }
                        }
                    }
                }
            }
            view telemetryAllocView : DiagramInterchange::EdgeView {
                expose saPhysicalToLogicalAllocation::telemetryToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 7.5;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 7.5;
                    attribute :>> wayPoints = ((((14, 0), 0, 34), 257, 0), 0, -34);
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::telemetryView;
                ref view :>> targetView ::> mappingView::physicalEnd::telemetryView;
            }
            view radarAllocView : DiagramInterchange::EdgeView {
                expose saPhysicalToLogicalAllocation::radarToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView;
                ref view :>> targetView ::> mappingView::physicalEnd::radarView;
            }
            view trackAllocView : DiagramInterchange::EdgeView {
                expose saPhysicalToLogicalAllocation::trackPortToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 7.5;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 7.5;
                    attribute :>> wayPoints = ((((14, 0), 0, 34), 302, 0), 0, -34);
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView::trackView;
                ref view :>> targetView ::> mappingView::physicalEnd::radarView::trackView;
            }
            view fusionAllocView : DiagramInterchange::EdgeView {
                expose saPhysicalToLogicalAllocation::fusionToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::fusionView;
                ref view :>> targetView ::> mappingView::physicalEnd::computerView::fusionView;
            }
        }
        view s3_NestedInternalTraceabilityView : StandardViewDefinitions::gv {
            doc /* Solution 3 deep nested port, subsystem, partition & task traceability. */
            part : 'S3 Allocation Layer Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            expose 'S3 Allocation Layer Legend';
            /* Exposing S3_SystemArchitecture::** includes package-owned saPhysicalToLogicalAllocation */
            expose sarMission::**;
            expose sarSoS::**;
            expose S3_SystemArchitecture::**;
            expose S3_EA_SA_Mappings::**;
            filter istype PartUsage | istype PortUsage | istype ActionUsage | istype AllocationUsage | istype Dependency | hastype Connector | hastype Specialization |
                    hastype FeatureMembership | Element::declaredName == "S3 Allocation Layer Legend";

            filter not (istype MetadataUsage);
            filter not Element::isLibraryElement;
            render Views::asInterconnectionDiagram;
        }
        view s3_EA_SA_AllocationTableView {
            doc /* Tabular query using root-qualified 'EA to SA Allocation' classifier path (OI-04). */
            expose S3_EA_SA_Mappings::**;
            filter istype EA_Allocate | istype Dependency;
            render Views::asElementTable;
        }
    }
}
