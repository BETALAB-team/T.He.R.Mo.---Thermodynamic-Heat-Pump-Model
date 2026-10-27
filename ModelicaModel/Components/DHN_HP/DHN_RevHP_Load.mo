within HeatPumpModel.Components.DHN_HP;
model DHN_RevHP_Load "RevHP load for DHN application (vectorized)"

  // --------------------------------------------------Blocks--------------------------------------------------------------------------------------------------------------------------------------
  DHN_HP_vs_1                           dHN_HP_vs_1_1(
    redeclare package Medium = Ref_Medium,
    redeclare package HE1_medium = Load_Medium,
    redeclare package HE2_medium = Dist_Medium,
    computeDischargeTemperature=false,
    redeclare parameter HeatPumpModel.Components.ReversibleHP.Compressor.CMP_data.CMP_poly CMP = CMP "Copeland, R410a variable speed",
    CMP_type= CMP_type,
    minF=minF,
    f_el=f_el,
    m_flow_nominal= m_flow_nominal,
    m_flow_HE1_nominal_heat= m_flow_HE1_nominal_heat,
    m_flow_HE1_nominal_cool= m_flow_HE1_nominal_cool,
    dp_HE1_nominal= dp_HE1_nominal,
    PP_HE1= PP_HE1,
    K_UA= K_UA,
    Tau_cost_HE1(displayUnit="min") = Tau_cost_HE1,
    UA_nom_heat_HE1=UA_nom_heat_HE1,
    UA_nom_cool_HE1=  UA_nom_cool_HE1,
    V_HE1(displayUnit="l") = V_HE1,
    UA_value_HE1= UA_value_HE1,
    secType= secType,
    m_flow_HE2_nominal= m_flow_HE2_nominal,
    m_flow_HE2_nominal_heat=m_flow_HE2_nominal_heat,
    m_flow_HE2_nominal_cool= m_flow_HE2_nominal_cool,
    dp_HE2_nominal=dp_HE2_nominal,
    PP_HE2= PP_HE2,
    K_UA_HE2=   K_UA_HE2,
    UA_nom_heat_HE2=UA_nom_heat_HE2,
    UA_nom_cool_HE2= UA_nom_cool_HE2,
    V_HE2(displayUnit="l") = V_HE2,
    Tau_cost_HE2(displayUnit="min") = Tau_cost_HE2,
    UA_value_HE2= UA_value_HE2,
    Operation_Mode = Operation_Mode,
    reverseActing=reverseActing,
    Tset(displayUnit="K") = Tset,
    controllerType_heat=controllerType_heat,
    k_heat=k_heat,
    Ti_heat=Ti_heat,
    f_nominal=f_nominal,
    Tdelay=Tdelay,
    fmin_Low=fmin_Low,
    fmin_High=fmin_High,
    Tsample=Tsample,
    p_def=p_def,
    t_def(displayUnit="min") = t_def,
    t_lock(displayUnit="min") =  t_lock)        annotation (Placement(transformation(extent={{-12,-32},{20,0}})));
  Modelica.Fluid.Sensors.Temperature T_supply(redeclare package Medium = Load_Medium) annotation (Placement(transformation(extent={{12,12},{24,20}})));
  Buildings.Fluid.MixingVolumes.MixingVolume vol(
    m_flow_nominal=m_flow_nominal_Load,
    V(displayUnit="l") = V,
    redeclare package Medium = Load_Medium,
    nPorts=2)                               annotation (Placement(transformation(extent={{-10,44},{10,64}})));
  Modelica.Thermal.HeatTransfer.Sources.PrescribedHeatFlow prescribedHeatFlow annotation (Placement(transformation(extent={{-62,46},{-46,62}})));
  Modelica.Blocks.Sources.RealExpression T_control(y=vol.T)
                                                           annotation (Placement(transformation(extent={{-30,-26},{-22,-14}})));
  Modelica.Fluid.Sensors.Temperature T_return(redeclare package Medium = Load_Medium) annotation (Placement(transformation(extent={{-24,10},{-12,20}})));
  Modelica.Blocks.Sources.RealExpression HeatFlow(y=-BuildLoad*1000) annotation (Placement(transformation(extent={{-84,46},{-68,62}})));
  Buildings.Fluid.Movers.FlowControlled_m_flow mov_Load(
    per=perPum_Load,
    inputType=Buildings.Fluid.Types.InputType.Constant,
    addPowerToMedium=false,
    nominalValuesDefineDefaultPressureCurve=false,
    m_flow_nominal=m_flow_nominal_Load,
    redeclare package Medium = Load_Medium,
    dp_nominal=dp_nominal_Load) annotation (Placement(transformation(
        extent={{-6,-6},{6,6}},
        rotation=0,
        origin={-26,-4})));
  Modelica.Fluid.Sources.Boundary_pT boundary_source(
    redeclare package Medium = Load_Medium, nPorts=1)
                                            annotation (Placement(transformation(
        extent={{-6,-6},{6,6}},
        rotation=0,
        origin={-68,32})));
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
  import HeatPumpModel.Components.ReversibleHP.HeatExchangers.Types.SecondaryType;
  //---------------------------------- Medium Call ------------------------------------------------------------------------------------------------------------------------------------------------

  replaceable package Ref_Medium = HeatPumpModel.Media.R410A
  constrainedby ExternalMedia.Media.CoolPropMedium
  "Refrigerant" annotation (choicesAllMatching=true, Dialog(group="Refrigerant"));
  //---------------------------------- HP parameters-----------------------------------------------------------------------------------------------------------------------------------------------

  replaceable package Load_Medium = Modelica.Media.Interfaces.PartialMedium annotation (choicesAllMatching=true, Dialog(group="Medium"));
  replaceable package Dist_Medium = Modelica.Media.Interfaces.PartialMedium annotation (choicesAllMatching=true, Dialog(group="Medium"));


  //-------------Input Parameters CMP-------------------------------------------------------------------------------------------------------------------------------------------------------------

  replaceable parameter HeatPumpModel.Components.ReversibleHP.Compressor.CMP_data.XHV0181P_9E9_ED3015A CMP constrainedby HeatPumpModel.Components.ReversibleHP.Compressor.CMP_data.CMP_poly "Polynomial compressor data" annotation (choices(choice(redeclare parameter
          HeatPumpModel.Components.ReversibleHP.Compressor.CMP_data.XHV0181P_9E9_ED3015A CMP "Copeland, R410a variable speed"), choice(redeclare parameter HeatPumpModel.Components.ReversibleHP.Compressor.CMP_data.VRJ028_K CMP "Danfoss, R410a variable speed")), Dialog(group="CMP"));
  parameter String CMP_type="Fixed speed" annotation (choices(
      choice="Fixed speed",
      choice="Variable speed 20 coeff",
      choice="Variable speed 30 coeff"), Dialog(group="CMP"));
  parameter Real minF( unit = "Hz") "minimum compressor frequency" annotation (Dialog(group="CMP"));
  parameter Real f_el "electrical heat losses through compressor envelope" annotation (Dialog(group="CMP"));

  //-------------Input Parameters HE1--------------------------------------------------------------------------------------------------------------------------------------------------------

  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal "Nominal mass flow rate. If the HP works mainyl in H mode, use heating, else cooling" annotation (Dialog(group="HE1"));
  parameter Modelica.Units.SI.MassFlowRate m_flow_HE1_nominal_heat "Nominal mass flow rate heating" annotation (Dialog(group="HE1"));
  parameter Modelica.Units.SI.MassFlowRate m_flow_HE1_nominal_cool "Nominal mass flow rate cooling" annotation (Dialog(group="HE1"));
  parameter Modelica.Units.SI.PressureDifference dp_HE1_nominal "Pressure difference" annotation (Dialog(group="HE1"));
  parameter Real PP_HE1(unit="K") = 2 "Condenser pinch point" annotation (Dialog(group="HE1"));
  parameter Real K_UA "Optimization parameter" annotation (Dialog(group="HE1"));
  parameter Modelica.Units.SI.Time Tau_cost_HE1(displayUnit="min") "Time Constant of Cond Filter" annotation (Dialog(group="HE1"));
  parameter Real UA_nom_heat_HE1(unit="W/K") "Nominal UA value" annotation (Dialog(group="HE1"));
  parameter Real UA_nom_cool_HE1(unit="W/K") "Nominal UA value" annotation (Dialog(group="HE1"));
  parameter Modelica.Units.SI.Volume V_HE1 "Volume" annotation (Dialog(group="HE1"));
  parameter String UA_value_HE1="Select how to calculate UA" annotation (choices(choice="Nominal value", choice="Parametric correlation"), Dialog(group="HE1"));

  //-------------Input Parameters HE2-------------------------------------------------------------------------------------------------------------------------------------------------------

  parameter  SecondaryType secType = SecondaryType.AirWater "Type of HP"
    annotation (Evaluate = true, Dialog(group = "HE2"));
  parameter Modelica.Units.SI.MassFlowRate m_flow_HE2_nominal "Nominal mass flow rate" annotation (Dialog(group="HE2"));
  parameter Modelica.Units.SI.MassFlowRate m_flow_HE2_nominal_heat "Nominal mass flow rate heating" annotation (Dialog(group="HE2"));
  parameter Modelica.Units.SI.MassFlowRate m_flow_HE2_nominal_cool "Nominal mass flow rate cooling" annotation (Dialog(group="HE2"));
  parameter Modelica.Units.SI.PressureDifference dp_HE2_nominal "Pressure difference" annotation (Dialog(group="HE2"));
  parameter Real PP_HE2(unit="K")  "Evaporator pinch point" annotation (Dialog(group="HE2"));
  parameter Real K_UA_HE2 "Optimization parameter" annotation (Dialog(group="HE2"));
  parameter Real UA_nom_heat_HE2(unit="W/K") "Heat transfer/ area product" annotation (Dialog(group="HE2"));
  parameter Real UA_nom_cool_HE2(unit="W/K") "Nominal UA value" annotation (Dialog(group="HE2"));
  parameter Modelica.Units.SI.Volume V_HE2 "Volume" annotation (Dialog(group="HE2"));
  parameter Modelica.Units.SI.Time Tau_cost_HE2(displayUnit="min") "Time Constant of Eva Filter" annotation (Dialog(group="HE2"));
  parameter String UA_value_HE2="Select how to calculate UA" annotation (choices(choice="Nominal value", choice="Parametric correlation"), Dialog(group="HE2"));

 //-------------Input Controller-------------------------------------------------------------------------------------------------------------------------------------------------------------------

  parameter String Operation_Mode =  "Select an operation mode" annotation (choices(choice = "Heating Mode",choice = "Cooling Mode"), Dialog(group = "Control"));
  parameter Boolean reverseActing=true "Set to true for reverse acting, or false for direct acting control action" annotation (Dialog(group="Control"));
  parameter Real Tset( unit = "K") "set point temperature" annotation (Dialog(group="Control"));
  parameter Modelica.Blocks.Types.SimpleController controllerType_heat=Modelica.Blocks.Types.SimpleController.PI "Type of controller" annotation (Dialog(group="Control"));
  parameter Real k_heat=1 "Gain of controller" annotation (Dialog(group="Control"));
  parameter Modelica.Units.SI.Time Ti_heat=0.5 "Time constant of Integrator block" annotation (Dialog(group="Control"));
  parameter Modelica.Units.SI.Time Td_heating=0.1 "Time constant of Derivative block" annotation (Dialog(group="Control"));
  parameter Real f_nominal( unit = "Hz")  "nominal compressor frequency" annotation (Dialog(group="CMP"));
  parameter Real Tdelay( unit = "s") "time dealy of compressor turning ON"
                                                                          annotation (Dialog(group="Control"));
  parameter Real fmin_Low( unit = "Hz") "minimum frequency hysteresis" annotation (Dialog(group="Control"));
  parameter Real fmin_High( unit = "Hz") "maximum frequency hysteresis" annotation (Dialog(group="Control"));

  //-------------Defrost---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

  parameter Real k_ice = 1 "AtW: scaling factor for ice formation" annotation (Dialog(group="Defrost", enable = secType == SecondaryType.AirWater));
  parameter Real Tsample(  unit = "s") "Sampling of defrost" annotation (Dialog(group = "Defrost",enable = secType == SecondaryType.AirWater));
  parameter Real p_def( unit = "bar") "evaporeating pressure at which defrost starts" annotation (Dialog(group = "Defrost",enable = secType == SecondaryType.AirWater));
  parameter Real t_def(unit="s") = 1200 "duration of the defrost phase" annotation (Dialog(group="Defrost",enable = secType == SecondaryType.AirWater));
  parameter Real t_lock(unit="s") = 600 "defrost forbidden for this time after start-up and after each defrost" annotation (Dialog(group="Defrost",enable = secType == SecondaryType.AirWater));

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
  connect(mov_Dist.port_a, port_a) annotation (Line(points={{-60,-76},{-60,-110},{-38,-110}}, color={0,127,255}));
  connect(T_control.y, dHN_HP_vs_1_1.Tmeas1) annotation (Line(points={{-21.6,-20},{-20,-20},{-20,-16},{-15.84,-16}}, color={0,0,127}));
  connect(mov_Load.port_b, dHN_HP_vs_1_1.Load_in) annotation (Line(points={{-20,-4},{-20,-4.48},{-13.6,-4.48}}, color={0,127,255}));
  connect(T_return.port, dHN_HP_vs_1_1.Load_in) annotation (Line(points={{-18,10},{-18,-4},{-16,-4},{-16,-4.48},{-13.6,-4.48}}, color={0,127,255}));
  connect(vol.ports[1], mov_Load.port_a) annotation (Line(points={{-1,44},{-1,34},{-40,34},{-40,-4},{-32,-4}}, color={0,127,255}));
  connect(boundary_source.ports[1], mov_Load.port_a) annotation (Line(points={{-62,32},{-40,32},{-40,-4},{-32,-4}}, color={0,127,255}));
  connect(dHN_HP_vs_1_1.Load_out, vol.ports[2]) annotation (Line(points={{21.6,-4.16},{48,-4.16},{48,34},{1,34},{1,44}}, color={0,127,255}));
  connect(T_supply.port, dHN_HP_vs_1_1.Load_out) annotation (Line(points={{18,12},{18,0},{21.6,0},{21.6,-4.16}}, color={0,127,255}));
  connect(mov_Dist.port_b, dHN_HP_vs_1_1.Source_in) annotation (Line(points={{-60,-64},{-36,-64},{-36,-27.2},{-13.6,-27.2}}, color={0,127,255}));
  connect(dHN_HP_vs_1_1.Source_out, port_b) annotation (Line(points={{21.6,-27.52},{42,-27.52},{42,-110}}, color={0,127,255}));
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
          lineColor={244,125,35},
          lineThickness=1,
          fillColor={255,128,0},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{40,-102},{42,-40}},
          lineColor={0,0,255},
          lineThickness=1,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-60,40},{60,40},{-60,-40},{-60,40}},
          lineColor={244,125,35},
          lineThickness=1,
          fillColor={255,128,0},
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
          extent={{-58,68},{62,10}},
          textColor={0,0,0},
          textString="SubStation RevHP

")}), Diagram(coordinateSystem(preserveAspectRatio=false)),
    uses(HeatPumpModel(version="1")));
end DHN_RevHP_Load;
