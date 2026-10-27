within HeatPumpModel.Components.DHN_HP;
model DHN_Carnot_Load "Carnot load for DHN application (vectorized)"

  // --------------------------------------------------Blocks--------------------------------------------------------------------------------------------------------------------------------------
  Buildings.Fluid.HeatPumps.Carnot_TCon heaPum(
    QCon_flow_nominal=QCon_flow_nominal,
    dTEva_nominal=dTEva_nominal,
    dTCon_nominal=dTCon_nominal,
    etaCarnot_nominal=etaCarnot_nominal,
    dp1_nominal(displayUnit="kPa") = 0,
    dp2_nominal(displayUnit="kPa") = 0,
    redeclare package Medium2 = Dist_Medium,
    redeclare package Medium1 = Load_Medium) annotation (Placement(transformation(extent={{18,-26},{-14,6}})));
  Modelica.Fluid.Sensors.Temperature T_supply(redeclare package Medium = Load_Medium) annotation (Placement(transformation(extent={{-26,4},{-14,12}})));
  Buildings.Fluid.MixingVolumes.MixingVolume vol(
    m_flow_nominal=m_flow_nominal_Load,
    V(displayUnit="l") = 0.5,
    nPorts=2,
    redeclare package Medium = Load_Medium) annotation (Placement(transformation(extent={{-10,44},{10,64}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow prescribedHeatFlow annotation (Placement(transformation(extent={{-62,46},{-46,62}})));
  Modelica.Blocks.Sources.RealExpression T_control(y=Tset) annotation (Placement(transformation(extent={{62,-14},{54,-2}})));
  Modelica.Fluid.Sensors.Temperature T_return(redeclare package Medium = Load_Medium) annotation (Placement(transformation(extent={{50,0},{62,10}})));
  Modelica.Blocks.Sources.RealExpression HeatFlow(y=-BuildLoad*1000) annotation (Placement(transformation(extent={{-84,46},{-68,62}})));
  Buildings.Fluid.Movers.FlowControlled_m_flow mov_Load(
    per=perPum_Load,
    inputType=Buildings.Fluid.Types.InputType.Constant,
    addPowerToMedium=false,
    nominalValuesDefineDefaultPressureCurve=false,
    m_flow_nominal=m_flow_nominal_Load,
    redeclare package Medium = Load_Medium,
    dp_nominal=dp_nominal_Load) annotation (Placement(transformation(
        extent={{6,-6},{-6,6}},
        rotation=90,
        origin={42,14})));
  Modelica.Fluid.Sources.Boundary_pT boundary_source(
    nPorts=1,
    redeclare package Medium = Load_Medium) annotation (Placement(transformation(
        extent={{6,-6},{-6,6}},
        rotation=0,
        origin={76,40})));
  Buildings.Fluid.Movers.FlowControlled_m_flow mov_Dist(
    per=perPum_Dist,
    inputType=Buildings.Fluid.Types.InputType.Constant,
    addPowerToMedium=false,
    nominalValuesDefineDefaultPressureCurve=false,
    m_flow_nominal=m_flow_nominal_Dist,
    redeclare package Medium = Dist_Medium,
    dp_nominal=dp_nominal_Dist) annotation (Placement(transformation(
        extent={{-6,-6},{6,6}},
        rotation=90,
        origin={-60,-70})));
  Modelica.Fluid.Interfaces.FluidPort_a port_a(redeclare package Medium = Dist_Medium) "Fluid connector a (positive design flow direction is from port_a to port_b)"
    annotation (Placement(transformation(extent={{-48,-120},{-28,-100}}), iconTransformation(extent={{-48,-120},{-28,-100}})));

  Modelica.Fluid.Interfaces.FluidPort_b port_b(redeclare package Medium = Dist_Medium) "Fluid connector b2 (positive design flow direction is from port_a2 to port_b2)"
    annotation (Placement(transformation(extent={{32,-120},{52,-100}}), iconTransformation(extent={{32,-120},{52,-100}})));

  Modelica.Blocks.Interfaces.RealInput BuildLoad annotation (Placement(transformation(extent={{-86,-12},{-62,12}}), iconTransformation(extent={{-86,-12},{-62,12}})));

  //---------------------------------- HP parameters-----------------------------------------------------------------------------------------------------------------------------------------------

  replaceable package Load_Medium = Modelica.Media.Interfaces.PartialMedium annotation (choicesAllMatching=true, Dialog(group="Medium"));
  replaceable package Dist_Medium = Modelica.Media.Interfaces.PartialMedium annotation (choicesAllMatching=true, Dialog(group="Medium"));
  parameter Modelica.Units.SI.HeatFlowRate QCon_flow_nominal=6000 "Nominal heating flow rate" annotation (Dialog(group="HP"));
  parameter Real etaCarnot_nominal=0.3 "Carnot effectiveness (=COP/COP_Carnot) used during simulation if use_eta_Carnot_nominal = true" annotation (Dialog(group="HP"));
  parameter Real Tset(unit="K", displayUnit = "degC") "TemperatUre set point" annotation (Dialog(goup="HP"));
  parameter Modelica.Units.SI.TemperatureDifference dTEva_nominal=-10 "Temperature difference evaporator outlet-inlet" annotation (Dialog(group="HP"));
  parameter Modelica.Units.SI.TemperatureDifference dTCon_nominal=10 "Temperature difference condenser outlet-inlet" annotation (Dialog(group="HP"));

  //----------------------------------Load Side --------------------------------------------------------------------------------------------------------------------------------------------------

  replaceable parameter Buildings.Fluid.Movers.Data.Generic perPum_Load "Pump performance record load side" annotation (Dialog(group="PumpLoad"), choicesAllMatching=true);
  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal_Load=0.15 "Nominal mass flow rate" annotation (Dialog(group="PumpLoad"));
  parameter Modelica.Units.SI.PressureDifference dp_nominal_Load=10000 "Nominal pressure raise, used for default pressure curve if not specified in record per" annotation (Dialog(group="PumpLoad"));


  //-----------------------------------Dist Side---------------------------------------------------------------------------------------------------------------------------------------------------

  replaceable parameter Buildings.Fluid.Movers.Data.Generic perPum_Dist "Pump performance record load side" annotation (Dialog(group="PumpDist"), choicesAllMatching=true);
  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal_Dist=0.15 "Nominal mass flow rate" annotation (Dialog(group="PumpDist"));
  parameter Modelica.Units.SI.PressureDifference dp_nominal_Dist=10000 "Nominal pressure raise, used for default pressure curve if not specified in record per" annotation (Dialog(group="PumpDist"));

  //---------------------------------------Load---------------------------------------------------------------------------------------------------------------------------------------------------

  parameter Modelica.Units.SI.Volume V(displayUnit="l") = 0.5 "Volume" annotation (Dialog(group="LoadVolume"));


equation
  connect(prescribedHeatFlow.port, vol.heatPort) annotation (Line(points={{-46,54},{-10,54}}, color={191,0,0}));
  connect(HeatFlow.y, prescribedHeatFlow.Q_flow) annotation (Line(points={{-67.2,54},{-62,54}}, color={0,0,127}));
  connect(mov_Dist.port_b, heaPum.port_a2) annotation (Line(points={{-60,-64},{-60,-19.6},{-14,-19.6}}, color={0,127,255}));
  connect(mov_Dist.port_a, port_a) annotation (Line(points={{-60,-76},{-60,-110},{-38,-110}}, color={0,127,255}));
  connect(heaPum.port_b2, port_b) annotation (Line(points={{18,-19.6},{88,-19.6},{88,-110},{42,-110}}, color={0,127,255}));
  connect(T_control.y, heaPum.TSet) annotation (Line(points={{53.6,-8},{32,-8},{32,4.4},{21.2,4.4}}, color={0,0,127}));
  connect(mov_Load.port_b, heaPum.port_a1) annotation (Line(points={{42,8},{42,0},{18,0},{18,-0.4}}, color={0,127,255}));
  connect(heaPum.port_b1, vol.ports[1]) annotation (Line(points={{-14,-0.4},{-30,-0.4},{-30,40},{-1,40},{-1,44}}, color={0,127,255}));
  connect(vol.ports[2], mov_Load.port_a) annotation (Line(points={{1,44},{2,44},{2,40},{42,40},{42,20}}, color={0,127,255}));
  connect(boundary_source.ports[1], mov_Load.port_a) annotation (Line(points={{70,40},{42,40},{42,20}}, color={0,127,255}));
  connect(T_return.port, heaPum.port_a1) annotation (Line(points={{56,0},{18,0},{18,-0.4}},               color={0,127,255}));
  connect(T_supply.port, heaPum.port_b1) annotation (Line(points={{-20,4},{-20,-0.4},{-14,-0.4}}, color={0,127,255}));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-60,40},{60,-40}},
          lineColor={0,0,0},
          lineThickness=0.5,
          fillColor={0,128,255},
          fillPattern=FillPattern.Solid),
        Line(
          points={{-40,-100}},
          color={0,0,255},
          thickness=1),
        Rectangle(
          extent={{-40,-100},{-38,-40}},
          lineColor={238,46,47},
          lineThickness=1,
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{40,-102},{42,-40}},
          lineColor={0,0,255},
          lineThickness=1,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-60,40},{60,40},{-60,-40},{-60,40}},
          lineColor={238,46,47},
          lineThickness=1,
          fillColor={255,0,0},
          fillPattern=FillPattern.Solid),
        Line(
          points={{-20,-52},{20,-52}},
          color={0,0,255},
          thickness=1),
        Polygon(
          points={{12,-48},{12,-56},{20,-52},{12,-48}},
          lineColor={0,0,255},
          lineThickness=1,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-48,70},{56,18}},
          textColor={0,0,0},
          textString="SubStation
")}), Diagram(coordinateSystem(preserveAspectRatio=false)));
end DHN_Carnot_Load;
