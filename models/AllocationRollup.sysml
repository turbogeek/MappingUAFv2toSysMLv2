package AllocationRollup {
  doc /* Abbreviated allocate / sub-allocate example: EA -> SA-Logical -> SA-Physical. */

  package EA_Viewpoint {
    private import ResourcesMetadata::*;
    #system part uavResource {
      #resourcePerformer part radar {
        perform action searchSector;
      }
      #resourcePerformer part trackFusion;
    }
  }

  package SA_LogicalViewpoint {
    part uavLogical {
      part logicalRadar {
        perform action detectTargets;
      }
      part trackCorrelator;
    }
  }

  package SA_PhysicalViewpoint {
    part uavPhysical {
      part aesaRadar {
        perform action runWaveform;
      }
      part missionComputer;
    }
  }

  package Mappings {
    private import SA_MappingExtensions::SA_MappingMetadata::*;
    private import EA_Viewpoint::*;
    private import SA_LogicalViewpoint::*;
    private import SA_PhysicalViewpoint::*;

    // Mapping 1: one top-level trace from EA to SA-Logical, three sub-allocations
    #eaAllocate allocation eaToLogical allocate resource ::> uavResource to logical ::> uavLogical {
      #eaAllocate allocation radarToLogical allocate resource.radar to logical.logicalRadar;
      #eaAllocate allocation searchToDetect allocate resource.radar.searchSector to logical.logicalRadar.detectTargets;
      #eaAllocate allocation fusionToCorrelator allocate resource.trackFusion to logical.trackCorrelator;
    }

    // Mapping 2: one top-level trace from SA-Logical to SA-Physical, three sub-allocations
    allocation logicalToPhysical allocate logical ::> uavLogical to physical ::> uavPhysical {
      allocation radarToPhysical allocate logical.logicalRadar to physical.aesaRadar;
      allocation detectToWaveform allocate logical.logicalRadar.detectTargets to physical.aesaRadar.runWaveform;
      allocation correlatorToComputer allocate logical.trackCorrelator to physical.missionComputer;
    }
  }

  package RollupViews {
    private import SysML::*;
    private import DS_Styles::CoreStylesComponents::*;
    private import Predicates::*;
    private import KerMLStyles::*;
    private import ArchitectureStyleSheets::LayerPredicates::*;
    private import EA_Viewpoint::*;
    private import SA_LogicalViewpoint::*;
    private import SA_PhysicalViewpoint::*;
    private import Mappings::*;

        part def 'Allocation Example Legend' :> StyleSheet {
            part 'EA Baseline Layers' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isMemberOfNamespace(element, EA_Viewpoint.metadata)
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
            part 'Pure SysML v2 SA Layers' :> rule {
                part :>> condition : FreeFormCondition {
                    calc :>> test {
                        isMemberOfNamespace(element, (SA_LogicalViewpoint.metadata, SA_PhysicalViewpoint.metadata))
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
                            isBridgeAllocation(element, Mappings.metadata)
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
        view eaToLogical_TopLevel : StandardViewDefinitions::gv {
            part : 'Allocation Example Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view sourceViewpoint : DiagramInterchange::NodeView {
                expose EA_Viewpoint;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 110;
                    attribute :>> width = 240;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavResource;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 45;
                        attribute :>> height = 39;
                        attribute :>> width = 200;
                    }
                }
            }
            view targetViewpoint : DiagramInterchange::NodeView {
                expose SA_LogicalViewpoint;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 440;
                    attribute :>> y = 0;
                    attribute :>> height = 110;
                    attribute :>> width = 240;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavLogical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 45;
                        attribute :>> height = 39;
                        attribute :>> width = 200;
                    }
                }
            }
            view allocView : DiagramInterchange::EdgeView {
                expose eaToLogical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> sourceViewpoint::uavView;
                ref view :>> targetView ::> targetViewpoint::uavView;
            }
        }
        view eaToLogical_ItemsMapped : StandardViewDefinitions::gv {
            part : 'Allocation Example Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view mappingView : DiagramInterchange::NodeView {
                expose eaToLogical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 320;
                    attribute :>> width = 780;
                }
                view resourceEnd : DiagramInterchange::NodeView {
                    expose eaToLogical::resource;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 55;
                        attribute :>> height = 245;
                        attribute :>> width = 270;
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavResource::radar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 50;
                            attribute :>> height = 108;
                            attribute :>> width = 230;
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose uavResource::radar::searchSector;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 15;
                                attribute :>> y = 50;
                                attribute :>> height = 39;
                                attribute :>> width = 195;
                            }
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavResource::trackFusion;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 185;
                            attribute :>> height = 39;
                            attribute :>> width = 230;
                        }
                    }
                }
                view logicalEnd : DiagramInterchange::NodeView {
                    expose eaToLogical::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 490;
                        attribute :>> y = 55;
                        attribute :>> height = 245;
                        attribute :>> width = 270;
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 50;
                            attribute :>> height = 108;
                            attribute :>> width = 230;
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose uavLogical::logicalRadar::detectTargets;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 20;
                                attribute :>> y = 50;
                                attribute :>> height = 39;
                                attribute :>> width = 195;
                            }
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavLogical::trackCorrelator;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 185;
                            attribute :>> height = 39;
                            attribute :>> width = 230;
                        }
                    }
                }
            }
            view radarAllocView : DiagramInterchange::EdgeView {
                expose eaToLogical::radarToLogical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> mappingView::resourceEnd::radarView;
                ref view :>> targetView ::> mappingView::logicalEnd::radarView;
            }
            view searchAllocView : DiagramInterchange::EdgeView {
                expose eaToLogical::searchToDetect;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::resourceEnd::radarView::searchView;
                ref view :>> targetView ::> mappingView::logicalEnd::radarView::searchView;
            }
            view fusionAllocView : DiagramInterchange::EdgeView {
                expose eaToLogical::fusionToCorrelator;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::resourceEnd::fusionView;
                ref view :>> targetView ::> mappingView::logicalEnd::fusionView;
            }
        }
        view logicalToPhysical_TopLevel : StandardViewDefinitions::gv {
            part : 'Allocation Example Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view sourceViewpoint : DiagramInterchange::NodeView {
                expose SA_LogicalViewpoint;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 110;
                    attribute :>> width = 240;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavLogical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 45;
                        attribute :>> height = 39;
                        attribute :>> width = 200;
                    }
                }
            }
            view targetViewpoint : DiagramInterchange::NodeView {
                expose SA_PhysicalViewpoint;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 440;
                    attribute :>> y = 0;
                    attribute :>> height = 110;
                    attribute :>> width = 240;
                }
                view uavView : DiagramInterchange::NodeView {
                    expose uavPhysical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 45;
                        attribute :>> height = 39;
                        attribute :>> width = 200;
                    }
                }
            }
            view allocView : DiagramInterchange::EdgeView {
                expose logicalToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> sourceViewpoint::uavView;
                ref view :>> targetView ::> targetViewpoint::uavView;
            }
        }
        view logicalToPhysical_ItemsMapped : StandardViewDefinitions::gv {
            part : 'Allocation Example Legend' :> DS_Views::CoreViews::sv::explicitlyAppliedStyleSheets;
            render Views::asInterconnectionDiagram;
            view mappingView : DiagramInterchange::NodeView {
                expose logicalToPhysical;
                render DiagramInterchange::asRegularNode {
                    attribute :>> x = 0;
                    attribute :>> y = 0;
                    attribute :>> height = 320;
                    attribute :>> width = 780;
                }
                view logicalEnd : DiagramInterchange::NodeView {
                    expose logicalToPhysical::logical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 20;
                        attribute :>> y = 55;
                        attribute :>> height = 245;
                        attribute :>> width = 270;
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavLogical::logicalRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 50;
                            attribute :>> height = 108;
                            attribute :>> width = 230;
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose uavLogical::logicalRadar::detectTargets;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 15;
                                attribute :>> y = 50;
                                attribute :>> height = 39;
                                attribute :>> width = 195;
                            }
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavLogical::trackCorrelator;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 185;
                            attribute :>> height = 39;
                            attribute :>> width = 230;
                        }
                    }
                }
                view physicalEnd : DiagramInterchange::NodeView {
                    expose logicalToPhysical::physical;
                    render DiagramInterchange::asRegularNode {
                        attribute :>> x = 490;
                        attribute :>> y = 55;
                        attribute :>> height = 245;
                        attribute :>> width = 270;
                    }
                    view radarView : DiagramInterchange::NodeView {
                        expose uavPhysical::aesaRadar;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 50;
                            attribute :>> height = 108;
                            attribute :>> width = 230;
                        }
                        view searchView : DiagramInterchange::NodeView {
                            expose uavPhysical::aesaRadar::runWaveform;
                            render DiagramInterchange::asRegularNode {
                                attribute :>> x = 20;
                                attribute :>> y = 50;
                                attribute :>> height = 39;
                                attribute :>> width = 195;
                            }
                        }
                    }
                    view fusionView : DiagramInterchange::NodeView {
                        expose uavPhysical::missionComputer;
                        render DiagramInterchange::asRegularNode {
                            attribute :>> x = 20;
                            attribute :>> y = 185;
                            attribute :>> height = 39;
                            attribute :>> width = 230;
                        }
                    }
                }
            }
            view radarAllocView : DiagramInterchange::EdgeView {
                expose logicalToPhysical::radarToPhysical;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 22;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 22;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView;
                ref view :>> targetView ::> mappingView::physicalEnd::radarView;
            }
            view searchAllocView : DiagramInterchange::EdgeView {
                expose logicalToPhysical::detectToWaveform;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::radarView::searchView;
                ref view :>> targetView ::> mappingView::physicalEnd::radarView::searchView;
            }
            view fusionAllocView : DiagramInterchange::EdgeView {
                expose logicalToPhysical::correlatorToComputer;
                render DiagramInterchange::asEdge {
                    attribute :>> targetOnBorder = sourceOnBorder::left;
                    attribute :>> yt = 19;
                    attribute :>> sourceOnBorder = sourceOnBorder::right;
                    attribute :>> ys = 19;
                }
                ref view :>> sourceView ::> mappingView::logicalEnd::fusionView;
                ref view :>> targetView ::> mappingView::physicalEnd::fusionView;
            }
        }
  }
}
