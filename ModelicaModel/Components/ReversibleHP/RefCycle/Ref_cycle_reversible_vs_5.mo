within HeatPumpModel.Components.ReversibleHP.RefCycle;
model Ref_cycle_reversible_vs_5 "Simplified evaluation to reduce computational cost - adapted to PHE vs 3"

  //-------------Define the medium type------------------------------------------------------------------------------------------------------------------------------------------------------------

  replaceable package Medium = ExternalMedia.Media.CoolPropMedium annotation (choices(
      choice(redeclare package Medium = ExternalMedia.Media.CoolPropMedium (mediumName="R290", substanceNames={"R290"}) "R290"),
      choice(redeclare package Medium = ExternalMedia.Media.CoolPropMedium (mediumName="R32", substanceNames={"R32"}) "R32"),
    choice(redeclare package Medium = ExternalMedia.Media.CoolPropMedium (mediumName="R410A", substanceNames={"R410A"}) "R410A")));

  //--------------Define Inputs--------------------------------------------------------------------------------------------------------------------------------------------------------------------

  Modelica.Blocks.Interfaces.RealInput T_ref_1(unit="K", displayUnit="degC") "condensing temperature - saturated vapor condenser temperature for zeotropic mixtures"
    annotation (Placement(transformation(extent={{-124,48},{-100,72}}), iconTransformation(extent={{-124,48},{-100,72}})));
  Modelica.Blocks.Interfaces.RealInput T_ref_2(unit="K", displayUnit="degC") "evaporating temperature (dew point)"
    annotation (Placement(transformation(extent={{-124,-72},{-100,-48}}), iconTransformation(extent={{-124,-72},{-100,-48}})));

  Modelica.Blocks.Interfaces.RealInput  CC_Wel[2]( unit="W") "Cooling capacity and Wel in standardised conditions"
    annotation (Placement(transformation(extent={{-122,-32},{-100,-10}}), iconTransformation(extent={{-122,-32},{-100,-10}})));
  Modelica.Blocks.Interfaces.RealInput SET(unit="K", displayUnit="degC") "evaporating temperature (dew point)"
    annotation (Placement(transformation(extent={{-124,-94},{-100,-70}}), iconTransformation(extent={{-124,-102},{-100,-78}})));
  Modelica.Blocks.Interfaces.RealInput LET(unit="K", displayUnit="degC") "evaporating temperature (dew point)"
    annotation (Placement(transformation(extent={{-124,80},{-100,104}}), iconTransformation(extent={{-124,78},{-100,102}})));

   //--------------HE parameters-------------------------------------------------------------------------------------------------------------------------------------------------------------------

  parameter HeatPumpModel.Components.ReversibleHP.Compressor.CMP_data.CMP_poly CMP "CMP data";
  parameter Real SH(unit="K") = 10 "superheat";
  parameter Real SBC(unit="K") = 5 "subcooling";
  parameter Real F=1 "Dabiri Correlation parameter";
  parameter Real f_el "Electrical losses trhough compressor envelope and oil";
  parameter Real PP_eva(unit="K") = 2 "Evaporator pinch point";
  parameter Real PP_cond(unit="K") = 2 "Condenser pinch point";
  parameter Real dT_lift_min(unit="K") = 5 "Minimum difference between condensing and evaporating temperature";
  parameter Real T_dis_max(unit="K", displayUnit="degC") = 423.15 "Maximum compressor discharge temperature";
  final parameter Real SH_map(unit="K") = CMP.SH_map "Superheat at which the compressor polynomials are defined";
  final parameter Real SBC_map(unit="K") = CMP.SBC_map "Subcooling at which the compressor polynomials are defined";

  //-------------- Numerical safeguards -----------------------------------------------------------------------------------------------------------------------------------------------------------
  parameter Real T_low(unit="K", displayUnit="degC") = 233.15 "Lower bound of the saturation temperatures passed to CoolProp"
  annotation (Dialog(tab="Numerics"));
  parameter Real T_crit(unit="K", displayUnit="degC") = Medium.fluidConstants[1].criticalTemperature
  "Critical temperature of the refrigerant (override manually if not provided by the medium)"
  annotation (Dialog(tab="Numerics"));
  parameter Real dT_crit(unit="K") = 3 "Minimum distance of the condensing temperature from the critical temperature"
  annotation (Dialog(tab="Numerics"));
  parameter Real dT_lim(unit="K") = 0.1 "Smoothing width of the temperature bounds"
  annotation (Dialog(tab="Numerics"));

 //-------------- Diagnostics --------------------------------------------------------------------------------------------------------------------------------------------------------------------
  parameter Boolean computeDischargeTemperature = false "= true, compute T2 (one additional CoolProp call)"
  annotation (Evaluate=true, Dialog(tab="Diagnostics"));

  //-------------- Mode-dependent routing of the inputs -------------------------------------------------------------------------------------------------------------------------------------------

  Real T_eva_in(unit="K") "Evaporating temperature requested by the evaporator side";
  Real T_cond_in(unit="K") "Condensing temperature requested by the condenser side";
  Real T_sec_eva(unit="K") "Secondary fluid temperature used for the evaporator pinch-point limit";
  Real T_sec_cond(unit="K") "Secondary fluid temperature used for the condenser pinch-point limit";

  //-------------- Refrigerant temperatures -------------------------------------------------------------------------------------------------------------------------------------------------------

  Real Teva(unit="K", displayUnit="degC") "Evaporating (dew) temperature, bounded";
  Real Tcond(unit="K", displayUnit="degC") "Condensing (dew) temperature, bounded";
  Real T1(unit="K", displayUnit="degC") "Suction temperature";
  Real T1_map(unit="K", displayUnit="degC") "Suction temperature in standardised conditions";
  Real T3(unit="K", displayUnit="degC") "Condenser outlet temperature";
  Real T3_map(unit="K", displayUnit="degC") "Condenser outlet temperature in standardised conditions";
  Real T_bub_cond(unit="K", displayUnit="degC") "Saturation temperature at the condenser outlet (bubble point for pseudo-pure fluids)";
  Real T2(unit="K", displayUnit="degC") "Discharge temperature (only if computeDischargeTemperature = true, else 0)";
  Real SH_real(unit="K") "Superheat after the pinch-point limitation";

  //-------------- Refrigerant states -------------------------------------------------------------------------------------------------------------------------------------------------------------

  Medium.SaturationProperties sat_eva "Saturation properties at Teva";
  Medium.SaturationProperties sat_cond "Saturation properties at Tcond";
  Medium.ThermodynamicState dewState_eva "Saturated vapour state at Teva: defines the evaporating (dew) pressure";
  Medium.ThermodynamicState dewState_cond "Saturated vapour state at Tcond: defines the condensing (dew) pressure";
  Medium.SaturationProperties sat_cond_out "Saturation properties at Pcond: bubble temperature at the condenser outlet";
  Medium.ThermodynamicState state1 "Compressor suction state";
  Medium.ThermodynamicState state1_map "Compressor suction state in standardised conditions";
  Medium.ThermodynamicState state2_iso "Isentropic discharge state";
  Medium.ThermodynamicState state2_iso_map "Isentropic discharge state in standardised conditions";

  //-------------- Refrigerant pressures ----------------------------------------------------------------------------------------------------------------------------------------------------------

  Real Peva(unit="Pa") "Evaporating pressure (pressure drops neglected)";
  Real Pcond(unit="Pa") "Condensing pressure (pressure drops neglected)";

  //-------------- Refrigerant enthalpies, densities, entropies -----------------------------------------------------------------------------------------------------------------------------------

  Real h1(unit="J/kg") "Suction enthalpy";
  Real h1_map(unit="J/kg") "Suction enthalpy in standardised conditions";
  Real d1(unit="kg/m3") "Suction density";
  Real d1_map(unit="kg/m3") "Suction density in standardised conditions";
  Real s1(unit="J/(kg.K)") "Suction entropy";
  Real s1_map(unit="J/(kg.K)") "Suction entropy in standardised conditions";
  Real h2_iso(unit="J/kg") "Isentropic discharge enthalpy";
  Real h2_iso_map(unit="J/kg") "Isentropic discharge enthalpy in standardised conditions";
  Real Dh_cmp(unit="J/kg") "Specific enthalpy rise across the compressor (unbounded)";
  Real h2_unb(unit="J/kg") "Discharge enthalpy without upper limitation";
  Real h2_max(unit="J/kg") "Discharge enthalpy at the maximum discharge temperature";
  Real h2(unit="J/kg") "Discharge enthalpy";
  Real h3(unit="J/kg") "Condenser outlet enthalpy";
  Real h4(unit="J/kg") "Evaporator inlet enthalpy";
  Real h4_map(unit="J/kg") "Evaporator inlet enthalpy in standardised conditions";

  //-------------- Mass flow rates and powers -----------------------------------------------------------------------------------------------------------------------------------------------------

  Real CC_map(unit="W") "Cooling capacity in standardised conditions";
  Real Wel_map(unit="W") "Electrical power in standardised conditions";
  Real m_ref_map(unit="kg/s") "Refrigerant mass flow rate in standardised conditions";
  Real m_ref(unit="kg/s") "Refrigerant mass flow rate";
  Real HC_ref(unit="W") "Heating capacity";
  Real CC_ref(unit="W") "Cooling capacity";
  Real HC_bal( unit = "W") "Heating capacity with thernal losses";
//-------------- Outputs -------------------- -----------------------------------------------------------------------------------------------------------------------------------------------------

Modelica.Blocks.Interfaces.RealOutput HE1_output "HC refrigerant and refrigerant mass flow rate in heating, else CC and m flow in cooling" annotation (Placement(transformation(
        extent={{-13,-13},{13,13}},
        rotation=90,
        origin={1,113}), iconTransformation(
        extent={{-13,-13},{13,13}},
        rotation=90,
        origin={1,113})));
  Modelica.Blocks.Interfaces.RealOutput HE2_output "CC refrigerant and refrigerant mass flow rate in heating, else HC and m flow in cooling" annotation (Placement(transformation(
        extent={{-21,-21},{21,21}},
        rotation=-90,
        origin={-1,-121}), iconTransformation(
        extent={{-12,-12},{12,12}},
        rotation=270,
        origin={0,-114})));
  Modelica.Blocks.Interfaces.IntegerInput HP_operatve_status annotation (Placement(transformation(extent={{-124,8},{-100,32}}), iconTransformation(extent={{-124,8},{-100,32}})));
  Modelica.Blocks.Interfaces.RealOutput Wel_ref(unit="W") "heating capacity calculated with refrigerant cycle"
    annotation (Placement(transformation(extent={{102,48},{144,90}}), iconTransformation(extent={{102,48},{144,90}})));
  Modelica.Blocks.Interfaces.RealOutput HP_efficency "COP in heating, EER in cooling"
    annotation (Placement(transformation(extent={{102,-110},{144,-68}}), iconTransformation(extent={{102,-86},{144,-44}})));

  // =================EQUATION BLOCK===============================================================================================================================================================

equation

  //--------------Calculation of saturation pressures and cmp inlet conditions---------------------------------------------------------------------------------------------------------------------

  if HP_operatve_status == 1 then
    T_eva_in = T_ref_2;
    T_cond_in = T_ref_1;
    T_sec_eva = SET;
    T_sec_cond = LET;
  else
    T_eva_in = T_ref_1;
    T_cond_in = T_ref_2;
    T_sec_eva = LET;
    T_sec_cond = SET;
  end if;

  //-------------- Bounded saturation temperatures ------------------------------------------------------------------------------------------------------------------------------------------------
  // The upper bound of Teva reproduces the original constraint Teva <= Tcond - 5 K.

  Tcond = Buildings.Utilities.Math.Functions.smoothLimit(T_cond_in, T_low + dT_lift_min, T_crit - dT_crit, dT_lim);
  Teva = Buildings.Utilities.Math.Functions.smoothLimit(T_eva_in, T_low, Tcond - dT_lift_min, dT_lim);

  //-------------- Saturation pressures (CoolProp calls 1-2) --------------------------------------------------------------------------------------------------------------------------------------

  sat_eva = Medium.setSat_T(Teva);
  sat_cond = Medium.setSat_T(Tcond);
  dewState_eva = Medium.setState_dT(sat_eva.dv, Teva);
  dewState_cond = Medium.setState_dT(sat_cond.dv, Tcond);
  Peva = dewState_eva.p;
  Pcond = dewState_cond.p;
  sat_cond_out = Medium.setSat_p(Pcond);
  T_bub_cond = sat_cond_out.Tsat;

  //-------------- Suction temperature ------------------------------------------------------------------------------------------------------------------------------------------------------------

  T1 = Buildings.Utilities.Math.Functions.smoothMin(Tcond -2,Buildings.Utilities.Math.Functions.smoothMax(
    Teva + 0.1,
    Buildings.Utilities.Math.Functions.smoothMin(Teva + SH, T_sec_eva - PP_eva, 0.1),
    0.1),0.1) "Suction temperature limited by the evaporator pinch point";
  T1_map = Teva + SH_map "Suction temperature in standardised conditions";
  SH_real = T1 - Teva;

  //-------------- Point 1: compressor suction (CoolProp calls 3-4) -------------------------------------------------------------------------------------------------------------------------------
  // One pT flash per state; enthalpy, density and entropy are read from the same state record.

  state1 = Medium.setState_pT(Peva, T1);
  state1_map = Medium.setState_pT(Peva, T1_map);

  h1 = Medium.specificEnthalpy(state1);
  d1 = Medium.density(state1);
  s1 = Medium.specificEntropy(state1);
  h1_map = Medium.specificEnthalpy(state1_map);
  d1_map = Medium.density(state1_map);
  s1_map = Medium.specificEntropy(state1_map);

  //-------------- Point 2: isentropic discharge (CoolProp calls 5-6) -----------------------------------------------------------------------------------------------------------------------------

  state2_iso = Medium.setState_ps(Pcond, s1);
  state2_iso_map = Medium.setState_ps(Pcond, s1_map);
  h2_iso = Medium.specificEnthalpy(state2_iso);
  h2_iso_map = Medium.specificEnthalpy(state2_iso_map);

//-------------- Points 3 and 4: condenser outlet and isenthalpic expansion (CoolProp calls 7-8) ------------------------------------------------------------------------------------------------

 T3 = Buildings.Utilities.Math.Functions.smoothMin(
    T_bub_cond - 0.1,
    Buildings.Utilities.Math.Functions.smoothMax(T_bub_cond - SBC, T_sec_cond + PP_cond, 0.1),
    0.1) "Condenser outlet temperature limited by the condenser pinch point";
  T3_map = T_bub_cond - SBC_map "Condenser outlet temperature in standardised conditions";

  h3 = Medium.specificEnthalpy_pT(Pcond, T3) "Condenser outlet enthalpy";
  h4_map = Medium.specificEnthalpy_pT(Pcond, T3_map) "Evaporator inlet enthalpy in standardised conditions (h3_map = h4_map)";
  h4 = h3 "Isenthalpic expansion";

//-------------- Dabiri correction: mass flow rate ----------------------------------------------------------------------------------------------------------------------------------------------

  CC_map = CC_Wel[1];
  Wel_map = CC_Wel[2];
  m_ref_map = CC_map/(h1_map - h4_map) "Refrigerant mass flow rate in standardised conditions";
  m_ref = m_ref_map*(1 + F*(d1/d1_map - 1)) "Refrigerant mass flow rate";

  //-------------- Dabiri correction: discharge enthalpy (CoolProp call 9) ------------------------------------------------------------------------------------------------------------------------

  Dh_cmp = (1 - f_el)*Wel_map*(h2_iso - h1)/(Buildings.Utilities.Math.Functions.smoothMax(m_ref_map, 1e-4, 1e-5)*(h2_iso_map - h1_map));
  h2_unb = Buildings.Utilities.Math.Functions.smoothMax(h1 + Dh_cmp, h1, 100) "Discharge enthalpy without upper limitation";
  h2_max = Medium.specificEnthalpy_pT(Pcond, T_dis_max, 1) "Maximum enthalpy allowed at the compressor outlet";
  h2 = Buildings.Utilities.Math.Functions.smoothMin(h2_unb, h2_max, 100) "Discharge enthalpy";

  //-------------- Calculation of Energy Balances--------------------------------------------------------------------------------------------------------------------------------------------------

  Wel_ref = Buildings.Utilities.Math.Functions.smoothMax(
    m_ref*(h2 - h1)/(1-f_el),
    1e-4,
    1) "calculation of cmp power using the refrigerant cycle";

  HC_ref = Buildings.Utilities.Math.Functions.smoothMax(
    m_ref*(h2 - h3),
    1e-4,
    1) "calculation of heating capacity using the refrigerant cycle";

  CC_ref = Buildings.Utilities.Math.Functions.smoothMax(
    m_ref*(h1 - h4),
    1e-4,
    1) "calculation of cooling  capacity using the refrigerant cycle";
  HC_bal = CC_ref + (1-f_el)*Wel_ref;

  //-------------- Output -------------------------------------------------------------------------------------------------------------------------------------------------

  if HP_operatve_status == 1 then
    HE1_output = HC_ref;
    HE2_output = CC_ref;
    HP_efficency = Buildings.Utilities.Math.Functions.smoothMax(HC_ref/Wel_ref, 1e-4, 1e-5) "COP";
  else
    HE1_output = CC_ref;
    HE2_output = HC_ref;
    HP_efficency = Buildings.Utilities.Math.Functions.smoothMax(CC_ref/Wel_ref, 1e-4, 1e-5) "EER";
  end if;

  //-------------- Optional diagnostics -----------------------------------------------------------------------------------------------------------------------------------------------------------
  // Evaluate=true removes the unused branch at translation: no CoolProp call when disabled.

  if computeDischargeTemperature then
    T2 = Medium.temperature_ph(Pcond, h2);
  else
    T2 = 0;
  end if;

  annotation (
    Icon(graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          lineThickness=1),
        Bitmap(extent={{-96,-74},{94,98}}, fileName="modelica://HeatPumpModel/../Incons/Immagine 2025-11-14 124316.png"),
        Text(
          extent={{-54,-66},{46,-84}},
          textColor={0,0,0},
          textString="%name
")}),
    Documentation(info="<html>
<p>
Reversible vapour-compression cycle with the Dabiri correction of compressor maps defined at
standardised superheat and subcooling. Points: 1 compressor suction, 2 compressor discharge,
3 condenser outlet, 4 evaporator inlet. Pressure drops are neglected.
</p>
</html>"));
end Ref_cycle_reversible_vs_5;
