package S4_Requirements {
    private import ScalarValues::*;
    package S4_SystemRequirements {
        private import RequirementDerivation::*;
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import EnterpriseArchitectureModel::EA_Strategy::*;
        requirement def RadarDetectionRangeReq {
            subject radarSub;
            attribute achievedRangeKm : Real;
            require constraint {
                achievedRangeKm >= 180.0
            }
        }
        #eaDerive #derivation connection radarRangeDerivation {
            end #original ::> eaDetectionObj;
            end #derive ::> S4_LogicalArchitecture::sysRadarReq;
        }
        requirement <'SA-COPY-02'> copiedAvailabilityReq :> eaAvailabilityObj;
    }
    package S4_LogicalArchitecture {
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import S4_SystemRequirements::*;
        part def LogicalRadarSub {
            attribute specRangeKm : Real default := 185.0;
            attribute specAvailability : Real default := 0.994;
        }
        part def UAV_Logical_S4;
        requirement <'SYS-REQ-101'> sysRadarReq : RadarDetectionRangeReq;
        part uavLogical_S4 : UAV_Logical_S4 {
            part logicalRadar : LogicalRadarSub;
        }
        #eaSatisfy satisfy requirement 'Logical Spec Range' ::> sysRadarReq by uavLogical_S4.logicalRadar {
            attribute :>> achievedRangeKm = uavLogical_S4.logicalRadar.specRangeKm;
        }
    }
    package S4_PhysicalArchitecture {
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import S4_SystemRequirements::*;
        private import S4_LogicalArchitecture::*;
        part def AESARadarHW_S4 {
            attribute measuredRangeKm : Real default := 195.0;
        }
        part def UAV_Physical_S4;
        part uavPhysical_S4 : UAV_Physical_S4 {
            part aesaRadarHW : AESARadarHW_S4;
        }
        allocation s4PhysicalToLogicalAlloc allocate uavLogical_S4.logicalRadar to uavPhysical_S4.aesaRadarHW;
        satisfy requirement 'Physical Measure of Range' ::> sysRadarReq {
            @eaSatisfy { verificationRationale = "The measuredRangeKm is the property to test."; }
            subject;
            attribute :>> achievedRangeKm = uavPhysical_S4.aesaRadarHW.measuredRangeKm;
        }
        #eaSatisfy satisfy requirement __unnamed21 ::> copiedAvailabilityReq {
            attribute :>> availabilityRatio = uavLogical_S4.logicalRadar.specAvailability;
        }
    }
    package S4_SatisfactionVariationsDemo {
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import S4_SystemRequirements::*;
        private import S4_PhysicalArchitecture::*;
        part radar_VarA : AESARadarHW_S4;
        #eaSatisfy satisfy S4_LogicalArchitecture::sysRadarReq by radar_VarA {
            attribute :>> achievedRangeKm = radar_VarA.measuredRangeKm;
        }
        part radar_VarB : AESARadarHW_S4 {
            #eaSatisfy satisfy S4_LogicalArchitecture::sysRadarReq {
                attribute :>> achievedRangeKm = radar_VarB.measuredRangeKm;
            }
        }
        part radar_VarC : AESARadarHW_S4;
        requirement verifiedRadarReq_VarC : RadarDetectionRangeReq :> S4_LogicalArchitecture::sysRadarReq {
            attribute :>> achievedRangeKm = radar_VarC.measuredRangeKm;
        }
        bind verifiedRadarReq_VarC.radarSub = radar_VarC;
    }
    package S4_Views {
        private import SysML::*;
        private import DS_Styles::CoreStylesComponents::*;
        private import Predicates::*;
        private import KerMLStyles::*;
        private import ArchitectureStyleSheets::LayerPredicates::*;
        private import EnterpriseArchitectureModel::EA_Strategy::*;
        private import EnterpriseArchitectureModel::EA_Resources::*;
        private import SA_MappingExtensions::SA_MappingMetadata::*;
        private import S4_SystemRequirements::*;
        private import S4_LogicalArchitecture::*;
        private import S4_PhysicalArchitecture::*;
        private import S4_SatisfactionVariationsDemo::*;
        part def 'S4 Architecture and Traceability Legend' :> StyleSheet {
            part 'EA Strategy & Resource Baseline' :> rule {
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
            part '#eaDerive Bridge Derivations' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isBridgeDerivation(element, (S4_SystemRequirements.metadata, S4_LogicalArchitecture.metadata, S4_PhysicalArchitecture.metadata,
                                                     S4_SatisfactionVariationsDemo.metadata))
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
                        isBridgeSatisfaction(element, (S4_SystemRequirements.metadata, S4_LogicalArchitecture.metadata, S4_PhysicalArchitecture.metadata,
                                                       S4_SatisfactionVariationsDemo.metadata))
                    }
                }
                part :>> style : ShapeStyle {
                    attribute :>> fillColor = "#A7F3D0";
                    attribute :>> penColor = "#059669";
                    attribute :>> lineWidth = 2;
                }
            }
            part 'Pure SysML v2 SA Design & Reqs' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isMemberOfNamespace(element, (S4_SystemRequirements.metadata, S4_LogicalArchitecture.metadata, S4_PhysicalArchitecture.metadata,
                                                      S4_SatisfactionVariationsDemo.metadata))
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
        view s4_EndToEndChainView : StandardViewDefinitions::gv {
            doc /* Solution 4 5-stage spine: Need -> Objective -> Derived SA Req -> Logical -> Physical. */
            part : 'S4 Architecture and Traceability Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            expose 'S4 Architecture and Traceability Legend';
            /* Expose needToRangeDerivation & radarRangeDerivation recursively so #derivation ends connect */
            expose eaSurveillanceNeed::**;
            expose eaDetectionObj::**;
            expose needToRangeDerivation::**;
            expose sysRadarReq::**;
            expose radarRangeDerivation::**;
            expose S4_LogicalArchitecture::**;
            expose S4_PhysicalArchitecture::**;
            filter istype PartUsage | istype RequirementUsage | istype SatisfyRequirementUsage | istype ConnectionUsage | istype AllocationUsage | hastype Connector |
                    hastype Specialization | hastype FeatureMembership | Element::declaredName == "S4 Architecture and Traceability Legend";

            filter not (istype MetadataUsage);
            filter not Element::isLibraryElement;
            render Views::asInterconnectionDiagram;
        }
        view s4_TopLevelTracesView : StandardViewDefinitions::gv {
            part : 'S4 Architecture and Traceability Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view EA_StrategyView : DiagramInterchange::NodeView {
                expose EnterpriseArchitectureModel::EA_Strategy;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 100;
                    attribute :>> width = 362;
                }
                view objView : DiagramInterchange::NodeView {
                    expose eaDetectionObj;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 338;
                    }
                }
            }
            view S4_LogicalView : DiagramInterchange::NodeView {
                expose S4_LogicalArchitecture;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 620;
                    attribute :>> y = 0;
                    attribute :>> height = 270;
                    attribute :>> width = 332;
                }
                view reqView : DiagramInterchange::NodeView {
                    expose sysRadarReq;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 308;
                    }
                }
                view radarView : DiagramInterchange::NodeView {
                    expose uavLogical_S4::logicalRadar;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 205;
                        attribute :>> height = 45;
                        attribute :>> width = 308;
                    }
                }
            }
            view S4_PhysicalView : DiagramInterchange::NodeView {
                expose S4_PhysicalArchitecture;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 165;
                    attribute :>> height = 105;
                    attribute :>> width = 362;
                }
                view radarView : DiagramInterchange::NodeView {
                    expose uavPhysical_S4::aesaRadarHW;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 338;
                    }
                }
            }
            view deriveView : DiagramInterchange::EdgeView {
                expose radarRangeDerivation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> EA_StrategyView::objView;
                ref view :>> targetView ::> S4_LogicalView::reqView;
            }
            view satisfyView : DiagramInterchange::EdgeView {
                expose 'Logical Spec Range';
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::bottom;
                    attribute :>> xt = 100;
                    attribute :>> sourceOnBorder = sourceOnBorder::top;
                    attribute :>> xs = 100;
                }
                ref view :>> sourceView ::> S4_LogicalView::radarView;
                ref view :>> targetView ::> S4_LogicalView::reqView;
            }
            view allocView : DiagramInterchange::EdgeView {
                expose s4PhysicalToLogicalAlloc;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> S4_LogicalView::radarView;
                ref view :>> targetView ::> S4_PhysicalView::radarView;
            }
        }
        view s4_ItemsMappedView : StandardViewDefinitions::gv {
            part : 'S4 Architecture and Traceability Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view EA_StrategyView : DiagramInterchange::NodeView {
                expose EnterpriseArchitectureModel::EA_Strategy;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 420;
                    attribute :>> width = 362;
                }
                view objView : DiagramInterchange::NodeView {
                    expose eaDetectionObj;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 338;
                    }
                }
                view needView : DiagramInterchange::NodeView {
                    expose eaSurveillanceNeed;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 190;
                        attribute :>> height = 45;
                        attribute :>> width = 338;
                    }
                }
                view availView : DiagramInterchange::NodeView {
                    expose eaAvailabilityObj;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 355;
                        attribute :>> height = 45;
                        attribute :>> width = 338;
                    }
                }
            }
            view S4_RequirementsView : DiagramInterchange::NodeView {
                expose S4_SystemRequirements;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 620;
                    attribute :>> y = 450;
                    attribute :>> height = 100;
                    attribute :>> width = 332;
                }
                view copyView : DiagramInterchange::NodeView {
                    expose copiedAvailabilityReq;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 308;
                    }
                }
            }
            view S4_LogicalView : DiagramInterchange::NodeView {
                expose S4_LogicalArchitecture;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 620;
                    attribute :>> y = 0;
                    attribute :>> height = 300;
                    attribute :>> width = 332;
                }
                view reqView : DiagramInterchange::NodeView {
                    expose sysRadarReq;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 45;
                        attribute :>> width = 308;
                    }
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavLogical_S4;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 185;
                        attribute :>> height = 103;
                        attribute :>> width = 308;
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical_S4::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 12;
                            attribute :>> y = 50;
                            attribute :>> height = 40;
                            attribute :>> width = 200;
                        }
                    }
                }
            }
            view S4_PhysicalView : DiagramInterchange::NodeView {
                expose S4_PhysicalArchitecture;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 450;
                    attribute :>> height = 160;
                    attribute :>> width = 362;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavPhysical_S4;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 12;
                        attribute :>> y = 40;
                        attribute :>> height = 105;
                        attribute :>> width = 338;
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavPhysical_S4::aesaRadarHW;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 126;
                            attribute :>> y = 50;
                            attribute :>> height = 40;
                            attribute :>> width = 200;
                        }
                    }
                }
            }
            view deriveView : DiagramInterchange::EdgeView {
                expose radarRangeDerivation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> EA_StrategyView::objView;
                ref view :>> targetView ::> S4_LogicalView::reqView;
            }
            view needObjView : DiagramInterchange::EdgeView {
                expose needToRangeDerivation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::bottom;
                    attribute :>> xt = 100;
                    attribute :>> sourceOnBorder = sourceOnBorder::top;
                    attribute :>> xs = 100;
                }
                ref view :>> sourceView ::> EA_StrategyView::needView;
                ref view :>> targetView ::> EA_StrategyView::objView;
            }
            view needAvailView : DiagramInterchange::EdgeView {
                expose needToAvailabilityDerivation;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::top;
                    attribute :>> xt = 100;
                    attribute :>> sourceOnBorder = sourceOnBorder::bottom;
                    attribute :>> xs = 100;
                }
                ref view :>> sourceView ::> EA_StrategyView::needView;
                ref view :>> targetView ::> EA_StrategyView::availView;
            }
            view satisfyView : DiagramInterchange::EdgeView {
                expose 'Logical Spec Range';
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::bottom;
                    attribute :>> xt = 52;
                    attribute :>> sourceOnBorder = sourceOnBorder::top;
                    attribute :>> xs = 40;
                }
                ref view :>> sourceView ::> S4_LogicalView::uavView::radarView;
                ref view :>> targetView ::> S4_LogicalView::reqView;
            }
            view allocView : DiagramInterchange::EdgeView {
                expose s4PhysicalToLogicalAlloc;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::right;
                    attribute :>> yt = 20;
                    attribute :>> sourceOnBorder = sourceOnBorder::left;
                    attribute :>> ys = 20;
                    attribute :>> wayPoints = ((-134, 0), 0, 305);
                }
                ref view :>> sourceView ::> S4_LogicalView::uavView::radarView;
                ref view :>> targetView ::> S4_PhysicalView::uavView::radarView;
            }
        }
        view s4_SatisfactionVariationsView : StandardViewDefinitions::gv {
            doc /* Solution 4 Variations 4A (external satisfy), 4B (owned satisfy) & 4C (subject '=' bind). */
            part : 'S4 Architecture and Traceability Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            expose 'S4 Architecture and Traceability Legend';
            expose sysRadarReq::**;
            expose S4_SatisfactionVariationsDemo::**;
            /* ReferenceUsage retains 'subject radarSub' so Variation 4C's 'bind ... = radar_VarC' anchors cleanly! */
            filter istype PartUsage | istype RequirementUsage | istype SatisfyRequirementUsage | istype ReferenceUsage | istype BindingConnectorAsUsage | hastype
                    Connector | hastype Specialization | hastype FeatureMembership | Element::declaredName == "S4 Architecture and Traceability Legend";

            filter not (istype MetadataUsage);
            filter not Element::isLibraryElement;
            render Views::asInterconnectionDiagram;
        }
        view 'How Satisfy becomes the binder for parametrics' : StandardViewDefinitions::gv {
            render Views::asInterconnectionDiagram;
            view S4_PhysicalArchitectureView : DiagramInterchange::NodeView {
                expose S4_PhysicalArchitecture;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 623;
                    attribute :>> y = 0;
                    attribute :>> height = 300;
                    attribute :>> width = 417;
                }
                view uavPhysical_S4View : DiagramInterchange::NodeView {
                    expose uavPhysical_S4;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 14;
                        attribute :>> y = 31;
                        attribute :>> height = 131;
                        attribute :>> width = 258;
                    }
                    view aesaRadarHWView : DiagramInterchange::NodeView {
                        expose uavPhysical_S4::aesaRadarHW;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 21;
                            attribute :>> y = 49;
                            attribute :>> height = 72;
                            attribute :>> width = 227;
                        }
                    }
                    view 'Physical Measure of RangeView1' : DiagramInterchange::EdgeView {
                        expose 'Physical Measure of Range';
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::top;
                            attribute :>> xt = 109;
                            attribute :>> sourceOnBorder = sourceOnBorder::left;
                            attribute :>> ys = 54;
                            attribute :>> wayPoints = (-105, 17);
                        }
                        ref view :>> sourceView ::> aesaRadarHWView;
                        ref view :>> targetView ::> S4_LogicalArchitectureView::sysRadarReqView;
                    }
                }
                view 'Physical Measure of RangeView' : DiagramInterchange::NodeView {
                    expose 'Physical Measure of Range';
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 10;
                        attribute :>> y = 178;
                        attribute :>> height = 105;
                        attribute :>> width = 387;
                    }
                }
            }
            view S4_LogicalArchitectureView : DiagramInterchange::NodeView {
                expose S4_LogicalArchitecture;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 414;
                    attribute :>> width = 532;
                }
                view 'Logical Spec RangeView' : DiagramInterchange::NodeView {
                    expose 'Logical Spec Range';
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 0;
                        attribute :>> y = 189;
                        attribute :>> height = 144;
                        attribute :>> width = 357;
                    }
                }
                view uavLogical_S4View : DiagramInterchange::NodeView {
                    expose uavLogical_S4;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 35;
                        attribute :>> y = 21;
                        attribute :>> height = 155;
                        attribute :>> width = 237;
                    }
                    view logicalRadarView : DiagramInterchange::NodeView {
                        expose uavLogical_S4::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 10;
                            attribute :>> y = 49;
                            attribute :>> height = 86;
                            attribute :>> width = 207;
                        }
                    }
                    view 'Logical Spec RangeView1' : DiagramInterchange::EdgeView {
                        expose 'Logical Spec Range';
                        render DiagramInterchange::asEdge {
                            attribute :>> targetOnBorder = sourceOnBorder::top;
                            attribute :>> xt = 87;
                            attribute :>> sourceOnBorder = sourceOnBorder::right;
                            attribute :>> ys = 64;
                            attribute :>> wayPoints = (116, 24);
                        }
                        ref view :>> sourceView ::> logicalRadarView;
                        ref view :>> targetView ::> sysRadarReqView;
                    }
                }
                view sysRadarReqView : DiagramInterchange::NodeView {
                    expose sysRadarReq;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 308;
                        attribute :>> y = 336;
                        attribute :>> height = 51;
                        attribute :>> width = 182;
                    }
                }
            }
            view RadarDetectionRangeReqView : DiagramInterchange::NodeView {
                expose RadarDetectionRangeReq;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 399;
                    attribute :>> y = 7;
                    attribute :>> height = 132;
                    attribute :>> width = 158;
                }
            }
        }
    }
}
