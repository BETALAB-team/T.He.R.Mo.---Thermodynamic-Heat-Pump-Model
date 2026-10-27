within HeatPumpModel.Experiments.DHN;
model DHN_test "Test vectorizes pumps to set the functioning of tthe block"
  parameter Integer nLoads  = 3
                           "number of loads";
  Buildings.DHC.Networks.Distribution2PipePlugFlow_v dis(
    nCon=nLoads,                                         redeclare package Medium = Buildings.Media.Water "Water",
    mDis_flow_nominal=1,
    mCon_flow_nominal=fill(0.3, nLoads),
    lDis={10,10,10},
    lEnd=0.01,
    v_nominal=0.5)                                                                                                 annotation (Placement(transformation(extent={{-6,-26},{34,-6}})));
  Buildings.Fluid.Movers.FlowControlled_dp mov(
    redeclare package Medium = Buildings.Media.Water "Water",
    redeclare Buildings.Fluid.Movers.Data.Generic per,
    inputType=Buildings.Fluid.Types.InputType.Constant,
    addPowerToMedium=false,
    m_flow_nominal=1,
    dp_nominal(displayUnit="kPa") = 20000) annotation (Placement(transformation(extent={{-26,-44},{-46,-24}})));
  Buildings.Fluid.Movers.FlowControlled_m_flow
                                           mov1[nLoads](
    redeclare package Medium = Buildings.Media.Water "Water",
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos25slash1to4 per,
    inputType=Buildings.Fluid.Types.InputType.Constant,
    addPowerToMedium=false,
    m_flow_nominal=0.3,
    dp_nominal(each displayUnit="kPa") = 20000) annotation (Placement(transformation(extent={{4,32},{24,52}})));
  Buildings.HeatTransfer.Sources.FixedTemperature
                                        gnd[nLoads](each T=285.15) "Ground"
    annotation (Placement(transformation(extent={{-18,-58},{2,-38}})));
  Buildings.HeatTransfer.Sources.FixedTemperature
                                        gnd1
                                           [nLoads+1](each T=285.15) "Ground"
    annotation (Placement(transformation(extent={{52,-60},{32,-40}})));
  Modelica.Fluid.Sources.Boundary_pT boundary_source1(redeclare package Medium = Buildings.Media.Water, nPorts=1)
                                       annotation (Placement(transformation(
        extent={{-6,-6},{6,6}},
        rotation=0,
        origin={-50,-62})));
equation
  connect(dis.port_bDisRet, mov.port_a) annotation (Line(points={{-6,-22},{-22,-22},{-22,-34},{-26,-34}}, color={0,127,255}));
  connect(mov.port_b, dis.port_aDisSup) annotation (Line(points={{-46,-34},{-60,-34},{-60,-14},{-6,-14},{-6,-16}},            color={0,127,255}));
  connect(dis.ports_bCon, mov1.port_a) annotation (Line(points={{2,-6},{2,42},{4,42}},
                                                                                color={0,127,255}));
  connect(mov1.port_b, dis.ports_aCon) annotation (Line(points={{24,42},{26,42},{26,-6}}, color={0,127,255}));
  connect(gnd.port, dis.heatPortsRet) annotation (Line(points={{2,-48},{8,-48},{8,-24},{6.6,-24},{6.6,-23.6}},  color={191,0,0}));
  connect(gnd1.port, dis.heatPortsDis) annotation (Line(points={{32,-50},{21.8,-50},{21.8,-14.4}},                   color={191,0,0}));
  connect(boundary_source1.ports[1], mov.port_a) annotation (Line(points={{-44,-62},{-22,-62},{-22,-34},{-26,-34}}, color={0,127,255}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(coordinateSystem(preserveAspectRatio=false)),
    experiment(
      StopTime=604800,
      Interval=3600,
      __Dymola_Algorithm="Radau"));
end DHN_test;
