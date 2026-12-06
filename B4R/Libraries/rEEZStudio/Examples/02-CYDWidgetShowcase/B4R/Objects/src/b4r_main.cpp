#include "B4RDefines.h"

B4R::Serial* b4r_main::_serial1;
B4R::B4REEZStudio* b4r_main::_eez;
B4R::B4RLOVYANGFXEX* b4r_main::_lcd;
ULong b4r_main::_lblp1title;
ULong b4r_main::_btnp1click;
ULong b4r_main::_btnp1toggle;
ULong b4r_main::_swp1test;
ULong b4r_main::_ckhp1test;
ULong b4r_main::_btnp1next;
ULong b4r_main::_btnp2prev;
ULong b4r_main::_lblp2title;
ULong b4r_main::_sldp2val;
ULong b4r_main::_barp2val;
ULong b4r_main::_ledp2status;
ULong b4r_main::_arcp2val;
ULong b4r_main::_btnp2next;
ULong b4r_main::_btnp3prev;
ULong b4r_main::_lblp3title;
ULong b4r_main::_sclp3gauge;
ULong b4r_main::_linep3needle;
ULong b4r_main::_spbp3val;
ULong b4r_main::_btnp3dec;
ULong b4r_main::_btnp3inc;
ULong b4r_main::_btnp3next;
ULong b4r_main::_btnp4prev;
ULong b4r_main::_lblp4title;
ULong b4r_main::_ddp4mode;
ULong b4r_main::_rolp4room;
ULong b4r_main::_chtp4sensor;
ULong b4r_main::_serp4temp;
ULong b4r_main::_btnp4next;
ULong b4r_main::_btnp5prev;
ULong b4r_main::_lblp5title;
ULong b4r_main::_tap5input;
ULong b4r_main::_kbp5keys;
ULong b4r_main::_btnp5home;
Int b4r_main::_clickcount;
static B4R::Serial be_gann1_3;
static B4R::B4REEZStudio be_gann2_3;
static B4R::B4RLOVYANGFXEX be_gann3_3;


 void MapObjects(B4R::Object* o) {
	b4r_main::_lblp1title = (ULong)objects.lbl_p1_title;
	b4r_main::_btnp1click = (ULong)objects.btn_p1_click;
	b4r_main::_btnp1toggle = (ULong)objects.btn_p1_toggle;
	b4r_main::_swp1test = (ULong)objects.sw_p1_test;
	b4r_main::_ckhp1test = (ULong)objects.ckh_p1_test;
	b4r_main::_btnp1next = (ULong)objects.btn_p1_next;
	b4r_main::_btnp2prev = (ULong)objects.btn_p2_prev;
	b4r_main::_lblp2title = (ULong)objects.lbl_p2_title;
	b4r_main::_sldp2val = (ULong)objects.sld_p2_val;
	b4r_main::_barp2val = (ULong)objects.bar_p2_val;
	b4r_main::_ledp2status = (ULong)objects.led_p2_status;
	b4r_main::_arcp2val = (ULong)objects.arc_p2_val;
	b4r_main::_btnp2next = (ULong)objects.btn_p2_next;
	b4r_main::_btnp3prev = (ULong)objects.btn_p3_prev;
	b4r_main::_lblp3title = (ULong)objects.lbl_p3_title;
	b4r_main::_sclp3gauge = (ULong)objects.scl_p3_gauge;
	b4r_main::_linep3needle = (ULong)objects.line_p3_needle;
	b4r_main::_spbp3val = (ULong)objects.spb_p3_val;
	b4r_main::_btnp3dec = (ULong)objects.btn_p3_dec;
	b4r_main::_btnp3inc = (ULong)objects.btn_p3_inc;
	b4r_main::_btnp3next = (ULong)objects.btn_p3_next;
	b4r_main::_btnp4prev = (ULong)objects.btn_p4_prev;
	b4r_main::_lblp4title = (ULong)objects.lbl_p4_title;
	b4r_main::_btnp4next = (ULong)objects.btn_p4_next;
	b4r_main::_ddp4mode = (ULong)objects.dd_p4_mode;
	b4r_main::_rolp4room = (ULong)objects.rol_p4_room;
	b4r_main::_chtp4sensor = (ULong)objects.cht_p4_sensor;
	b4r_main::_btnp5prev = (ULong)objects.btn_p5_prev;
	b4r_main::_lblp5title = (ULong)objects.lbl_p5_title;
	b4r_main::_btnp5home = (ULong)objects.btn_p5_home;
	b4r_main::_tap5input = (ULong)objects.ta_p5_input;
	b4r_main::_kbp5keys = (ULong)objects.kb_p5_keys;
}
void b4r_main::_appstart(){
const UInt cp = B4R::StackMemory::cp;
Byte be_ann44_13e1[1];
B4R::Array be_ann44_13e2;
B4R::Array* _nl = NULL;
B4R::B4RString be_ann45_12;
B4R::Object be_ann45_14;
B4R::Object be_ann45_16;
B4R::B4RString be_ann45_18;
B4R::Object be_ann45_20;
B4R::Object be_ann45_22;
B4R::B4RString be_ann45_24;
B4R::Object be_ann45_26;
B4R::Object be_ann45_28;
B4R::B4RString be_ann45_30;
B4R::Object be_ann45_32;
B4R::Object* be_ann45_33e1[7];
B4R::Array be_ann45_33e2;
B4R::B4RString be_ann46_12;
B4R::Object be_ann46_14;
B4R::Object be_ann46_16;
B4R::B4RString be_ann46_18;
B4R::Object be_ann46_20;
B4R::Object be_ann46_22;
B4R::B4RString be_ann46_24;
B4R::Object be_ann46_26;
B4R::Object be_ann46_28;
B4R::B4RString be_ann46_30;
B4R::Object be_ann46_32;
B4R::Object* be_ann46_33e1[7];
B4R::Array be_ann46_33e2;
 //BA.debugLineNum = 44;BA.debugLine="Private Sub AppStart";
 //BA.debugLineNum = 45;BA.debugLine="Serial1.Initialize(115200)";
b4r_main::_serial1->Initialize((ULong) (115200));
 //BA.debugLineNum = 46;BA.debugLine="Log(\"[AppStart] Starting CYDWidgetShowcase v0.40.";
B4R::Common::LogHelper(1,102,F("[AppStart] Starting CYDWidgetShowcase v0.40..."));
 //BA.debugLineNum = 49;BA.debugLine="lcd.Initialize(\"LCD_TOUCHED\")";
b4r_main::_lcd->Initialize(_lcd_touched);
 //BA.debugLineNum = 50;BA.debugLine="lcd.DisplayRotation = 3";
b4r_main::_lcd->setDisplayRotation((Byte) (3));
 //BA.debugLineNum = 51;BA.debugLine="lcd.Brightness = 255";
b4r_main::_lcd->setBrightness((Byte) (255));
 //BA.debugLineNum = 54;BA.debugLine="eez.Initialize(\"EEZ_Click\", 320, 240)";
b4r_main::_eez->Initialize(_eez_click,(UInt) (320),(UInt) (240));
 //BA.debugLineNum = 55;BA.debugLine="AddLooper(\"LoopEEZ\")";
B4R::__c->AddLooper(_loopeez);
 //BA.debugLineNum = 58;BA.debugLine="RunNative(\"MapObjects\", Null)";
Common_RunNative(MapObjects,Common_Null);
 //BA.debugLineNum = 61;BA.debugLine="eez.RegisterClick(btnP1Next, 1)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp1next,1);
 //BA.debugLineNum = 62;BA.debugLine="eez.RegisterClick(btnP2Prev, 2)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp2prev,2);
 //BA.debugLineNum = 63;BA.debugLine="eez.RegisterClick(btnP2Next, 3)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp2next,3);
 //BA.debugLineNum = 64;BA.debugLine="eez.RegisterClick(btnP3Prev, 4)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp3prev,4);
 //BA.debugLineNum = 65;BA.debugLine="eez.RegisterClick(btnP3Next, 5)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp3next,5);
 //BA.debugLineNum = 66;BA.debugLine="eez.RegisterClick(btnP4Prev, 6)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp4prev,6);
 //BA.debugLineNum = 67;BA.debugLine="eez.RegisterClick(btnP4Next, 7)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp4next,7);
 //BA.debugLineNum = 68;BA.debugLine="eez.RegisterClick(btnP5Prev, 8)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp5prev,8);
 //BA.debugLineNum = 69;BA.debugLine="eez.RegisterClick(btnP5Home, 9)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp5home,9);
 //BA.debugLineNum = 72;BA.debugLine="eez.RegisterClick(btnP1Click, 10)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp1click,10);
 //BA.debugLineNum = 73;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", btnP";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_btnp1toggle,11);
 //BA.debugLineNum = 74;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", swP1";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_swp1test,12);
 //BA.debugLineNum = 75;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", ckhP";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_ckhp1test,13);
 //BA.debugLineNum = 77;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", sldP";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_sldp2val,20);
 //BA.debugLineNum = 78;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", arcP";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_arcp2val,21);
 //BA.debugLineNum = 79;BA.debugLine="eez.SetLedColor(ledP2Status, 0x00CC44)";
b4r_main::_eez->SetLedColor(b4r_main::_ledp2status,(ULong) (((Int)0x00cc44)));
 //BA.debugLineNum = 80;BA.debugLine="eez.SetLedOn(ledP2Status, True)";
b4r_main::_eez->SetLedOn(b4r_main::_ledp2status,Common_True);
 //BA.debugLineNum = 82;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", spbP";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_spbp3val,30);
 //BA.debugLineNum = 83;BA.debugLine="eez.RegisterClick(btnP3Dec, 31)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp3dec,31);
 //BA.debugLineNum = 84;BA.debugLine="eez.RegisterClick(btnP3Inc, 32)";
b4r_main::_eez->RegisterClick(b4r_main::_btnp3inc,32);
 //BA.debugLineNum = 85;BA.debugLine="eez.SetSpinboxValue(spbP3Val, 21)";
b4r_main::_eez->SetSpinboxValue(b4r_main::_spbp3val,21);
 //BA.debugLineNum = 86;BA.debugLine="eez.SetScaleNeedleValue(sclP3Gauge, lineP3Needle,";
b4r_main::_eez->SetScaleNeedleValue(b4r_main::_sclp3gauge,b4r_main::_linep3needle,(Int) (-15),21);
 //BA.debugLineNum = 88;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", ddP4";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_ddp4mode,40);
 //BA.debugLineNum = 89;BA.debugLine="eez.RegisterValueChanged(\"EEZ_ValueChanged\", rolP";
b4r_main::_eez->RegisterValueChanged(_eez_valuechanged,b4r_main::_rolp4room,41);
 //BA.debugLineNum = 90;BA.debugLine="Dim nl() As Byte = Array As Byte(10)";
_nl = be_ann44_13e2.create(be_ann44_13e1,1,1,(Byte) (10));
 //BA.debugLineNum = 91;BA.debugLine="eez.SetDropdownOptions(ddP4Mode, JoinBytes(Array(";
b4r_main::_eez->SetDropdownOptions(b4r_main::_ddp4mode,B4R::__c->JoinBytes(be_ann45_33e2.create(be_ann45_33e1,7,100,be_ann45_14.wrapPointer(be_ann45_12.wrap("Auto")->GetBytes()),be_ann45_16.wrapPointer(_nl),be_ann45_20.wrapPointer(be_ann45_18.wrap("Heat")->GetBytes()),be_ann45_22.wrapPointer(_nl),be_ann45_26.wrapPointer(be_ann45_24.wrap("Cool")->GetBytes()),be_ann45_28.wrapPointer(_nl),be_ann45_32.wrapPointer(be_ann45_30.wrap("Off")->GetBytes()))));
 //BA.debugLineNum = 92;BA.debugLine="eez.SetRollerOptions(rolP4Room, JoinBytes(Array(\"";
b4r_main::_eez->SetRollerOptions(b4r_main::_rolp4room,B4R::__c->JoinBytes(be_ann46_33e2.create(be_ann46_33e1,7,100,be_ann46_14.wrapPointer(be_ann46_12.wrap("Living")->GetBytes()),be_ann46_16.wrapPointer(_nl),be_ann46_20.wrapPointer(be_ann46_18.wrap("Bedroom")->GetBytes()),be_ann46_22.wrapPointer(_nl),be_ann46_26.wrapPointer(be_ann46_24.wrap("Kitchen")->GetBytes()),be_ann46_28.wrapPointer(_nl),be_ann46_32.wrapPointer(be_ann46_30.wrap("Office")->GetBytes()))),Common_False);
 //BA.debugLineNum = 93;BA.debugLine="serP4Temp = eez.AddChartSeries(chtP4Sensor, 0xFF3";
b4r_main::_serp4temp = b4r_main::_eez->AddChartSeries(b4r_main::_chtp4sensor,(ULong) (((Int)0xff3300)));
 //BA.debugLineNum = 95;BA.debugLine="eez.SetKeyboardTextarea(kbP5Keys, taP5Input)";
b4r_main::_eez->SetKeyboardTextarea(b4r_main::_kbp5keys,b4r_main::_tap5input);
 //BA.debugLineNum = 96;BA.debugLine="End Sub";
B4R::StackMemory::cp = cp;
}
void b4r_main::_eez_click(Int _tag){
const UInt cp = B4R::StackMemory::cp;
B4R::B4RString be_ann71_14;
B4R::B4RString* be_ann71_26e1[2];
B4R::Array be_ann71_26e2;
 //BA.debugLineNum = 110;BA.debugLine="Private Sub EEZ_Click(Tag As Int)";
 //BA.debugLineNum = 111;BA.debugLine="Select Tag";
switch (_tag) {
case 1: 
case 4: {
 //BA.debugLineNum = 112;BA.debugLine="Case 1, 4: eez.LoadScreen(2) ' -> Sliders";
b4r_main::_eez->LoadScreen(2);
 break; }
case 2: 
case 9: {
 //BA.debugLineNum = 113;BA.debugLine="Case 2, 9: eez.LoadScreen(1) ' -> Main";
b4r_main::_eez->LoadScreen(1);
 break; }
case 3: 
case 6: {
 //BA.debugLineNum = 114;BA.debugLine="Case 3, 6: eez.LoadScreen(3) ' -> Gauges";
b4r_main::_eez->LoadScreen(3);
 break; }
case 5: 
case 8: {
 //BA.debugLineNum = 115;BA.debugLine="Case 5, 8: eez.LoadScreen(4) ' -> Lists";
b4r_main::_eez->LoadScreen(4);
 break; }
case 7: {
 //BA.debugLineNum = 116;BA.debugLine="Case 7: eez.LoadScreen(5)    ' -> Input";
b4r_main::_eez->LoadScreen(5);
 break; }
case 10: {
 //BA.debugLineNum = 118;BA.debugLine="ClickCount = ClickCount + 1";
b4r_main::_clickcount = (Int) (b4r_main::_clickcount+1);
 //BA.debugLineNum = 119;BA.debugLine="eez.SetLabelText(lblP1Title, JoinStrings(Array";
b4r_main::_eez->SetLabelText(b4r_main::_lblp1title,B4R::__c->JoinStrings(be_ann71_26e2.create(be_ann71_26e1,2,100,be_ann71_14.wrap("Clicked: "),B4R::__c->NumberFormat(b4r_main::_clickcount,(Byte) (0),(Byte) (0))))->GetBytes());
 break; }
case 31: {
 //BA.debugLineNum = 120;BA.debugLine="Case 31: eez.SpinboxDecrement(spbP3Val)";
b4r_main::_eez->SpinboxDecrement(b4r_main::_spbp3val);
 break; }
case 32: {
 //BA.debugLineNum = 121;BA.debugLine="Case 32: eez.SpinboxIncrement(spbP3Val)";
b4r_main::_eez->SpinboxIncrement(b4r_main::_spbp3val);
 break; }
}
;
 //BA.debugLineNum = 123;BA.debugLine="End Sub";
B4R::StackMemory::cp = cp;
}
void b4r_main::_eez_valuechanged(Int _tag,Int _value){
const UInt cp = B4R::StackMemory::cp;
B4R::B4RString be_ann81_14;
B4R::B4RString be_ann81_27;
B4R::B4RString* be_ann81_39e1[4];
B4R::Array be_ann81_39e2;
B4R::B4RString be_ann91_14;
B4R::B4RString be_ann91_27;
B4R::B4RString* be_ann91_28e1[3];
B4R::Array be_ann91_28e2;
B4R::B4RString be_ann94_14;
B4R::B4RString* be_ann94_26e1[2];
B4R::Array be_ann94_26e2;
 //BA.debugLineNum = 126;BA.debugLine="Private Sub EEZ_ValueChanged(Tag As Int, Value As";
 //BA.debugLineNum = 127;BA.debugLine="Select Tag";
switch (_tag) {
case 11: 
case 12: 
case 13: {
 //BA.debugLineNum = 129;BA.debugLine="eez.SetLabelText(lblP1Title, JoinStrings(Array";
b4r_main::_eez->SetLabelText(b4r_main::_lblp1title,B4R::__c->JoinStrings(be_ann81_39e2.create(be_ann81_39e1,4,100,be_ann81_14.wrap("Tag "),B4R::__c->NumberFormat(_tag,(Byte) (0),(Byte) (0)),be_ann81_27.wrap(": "),B4R::__c->NumberFormat(_value,(Byte) (0),(Byte) (0))))->GetBytes());
 break; }
case 20: {
 //BA.debugLineNum = 131;BA.debugLine="eez.SetBarValue(barP2Val, Value, True)";
b4r_main::_eez->SetBarValue(b4r_main::_barp2val,_value,Common_True);
 //BA.debugLineNum = 132;BA.debugLine="eez.SetArcValue(arcP2Val, Value)";
b4r_main::_eez->SetArcValue(b4r_main::_arcp2val,_value);
 //BA.debugLineNum = 133;BA.debugLine="eez.SetLedBrightness(ledP2Status, (Value * 255)";
b4r_main::_eez->SetLedBrightness(b4r_main::_ledp2status,(Byte) ((_value*255)/(Double)100));
 break; }
case 21: {
 //BA.debugLineNum = 135;BA.debugLine="eez.SetSliderValue(sldP2Val, Value, True)";
b4r_main::_eez->SetSliderValue(b4r_main::_sldp2val,_value,Common_True);
 //BA.debugLineNum = 136;BA.debugLine="eez.SetBarValue(barP2Val, Value, True)";
b4r_main::_eez->SetBarValue(b4r_main::_barp2val,_value,Common_True);
 break; }
case 30: {
 //BA.debugLineNum = 138;BA.debugLine="eez.SetScaleNeedleValue(sclP3Gauge, lineP3Needl";
b4r_main::_eez->SetScaleNeedleValue(b4r_main::_sclp3gauge,b4r_main::_linep3needle,(Int) (-15),_value);
 //BA.debugLineNum = 139;BA.debugLine="eez.SetLabelText(lblP3Title, JoinStrings(Array";
b4r_main::_eez->SetLabelText(b4r_main::_lblp3title,B4R::__c->JoinStrings(be_ann91_28e2.create(be_ann91_28e1,3,100,be_ann91_14.wrap("Temp: "),B4R::__c->NumberFormat(_value,(Byte) (0),(Byte) (0)),be_ann91_27.wrap(" C")))->GetBytes());
 break; }
case 40: 
case 41: {
 //BA.debugLineNum = 141;BA.debugLine="eez.SetChartNextValue(chtP4Sensor, serP4Temp, (";
b4r_main::_eez->SetChartNextValue(b4r_main::_chtp4sensor,b4r_main::_serp4temp,(Int) ((_value+1)*20));
 //BA.debugLineNum = 142;BA.debugLine="eez.SetLabelText(lblP4Title, JoinStrings(Array";
b4r_main::_eez->SetLabelText(b4r_main::_lblp4title,B4R::__c->JoinStrings(be_ann94_26e2.create(be_ann94_26e1,2,100,be_ann94_14.wrap("Sel #"),B4R::__c->NumberFormat(_value,(Byte) (0),(Byte) (0))))->GetBytes());
 break; }
}
;
 //BA.debugLineNum = 144;BA.debugLine="End Sub";
B4R::StackMemory::cp = cp;
}
void b4r_main::_lcd_touched(ULong _x,ULong _y){
const UInt cp = B4R::StackMemory::cp;
 //BA.debugLineNum = 104;BA.debugLine="Private Sub LCD_TOUCHED(x As ULong, y As ULong)";
 //BA.debugLineNum = 105;BA.debugLine="Log(\"[LCD_TOUCHED] x=\", x, \", y=\", y)";
B4R::Common::LogHelper(4,102,F("[LCD_TOUCHED] x="),6,_x,102,F(", y="),6,_y);
 //BA.debugLineNum = 106;BA.debugLine="eez.SetTouch(x, y)";
b4r_main::_eez->SetTouch(_x,_y);
 //BA.debugLineNum = 107;BA.debugLine="End Sub";
B4R::StackMemory::cp = cp;
}
void b4r_main::_loopeez(){
const UInt cp = B4R::StackMemory::cp;
 //BA.debugLineNum = 99;BA.debugLine="Private Sub LoopEEZ";
 //BA.debugLineNum = 100;BA.debugLine="eez.Tick";
b4r_main::_eez->Tick();
 //BA.debugLineNum = 101;BA.debugLine="End Sub";
B4R::StackMemory::cp = cp;
}

void b4r_main::initializeProcessGlobals() {
     B4R::StackMemory::buffer = (byte*)malloc(STACK_BUFFER_SIZE);
     b4r_main::_process_globals();

   
}
void b4r_main::_process_globals(){
const UInt cp = B4R::StackMemory::cp;
 //BA.debugLineNum = 22;BA.debugLine="Sub Process_Globals";
 //BA.debugLineNum = 23;BA.debugLine="Public Serial1 As Serial";
b4r_main::_serial1 = &be_gann1_3;
 //BA.debugLineNum = 24;BA.debugLine="Private eez As EEZStudio";
b4r_main::_eez = &be_gann2_3;
 //BA.debugLineNum = 25;BA.debugLine="Private lcd As LovyanGFXEx";
b4r_main::_lcd = &be_gann3_3;
 //BA.debugLineNum = 29;BA.debugLine="Private lblP1Title, btnP1Click, btnP1Toggle, swP1";
b4r_main::_lblp1title = 0L;
b4r_main::_btnp1click = 0L;
b4r_main::_btnp1toggle = 0L;
b4r_main::_swp1test = 0L;
b4r_main::_ckhp1test = 0L;
b4r_main::_btnp1next = 0L;
 //BA.debugLineNum = 31;BA.debugLine="Private btnP2Prev, lblP2Title, sldP2Val, barP2Val";
b4r_main::_btnp2prev = 0L;
b4r_main::_lblp2title = 0L;
b4r_main::_sldp2val = 0L;
b4r_main::_barp2val = 0L;
b4r_main::_ledp2status = 0L;
b4r_main::_arcp2val = 0L;
b4r_main::_btnp2next = 0L;
 //BA.debugLineNum = 33;BA.debugLine="Private btnP3Prev, lblP3Title, sclP3Gauge, lineP3";
b4r_main::_btnp3prev = 0L;
b4r_main::_lblp3title = 0L;
b4r_main::_sclp3gauge = 0L;
b4r_main::_linep3needle = 0L;
b4r_main::_spbp3val = 0L;
b4r_main::_btnp3dec = 0L;
b4r_main::_btnp3inc = 0L;
b4r_main::_btnp3next = 0L;
 //BA.debugLineNum = 35;BA.debugLine="Private btnP4Prev, lblP4Title, ddP4Mode, rolP4Roo";
b4r_main::_btnp4prev = 0L;
b4r_main::_lblp4title = 0L;
b4r_main::_ddp4mode = 0L;
b4r_main::_rolp4room = 0L;
b4r_main::_chtp4sensor = 0L;
b4r_main::_serp4temp = 0L;
b4r_main::_btnp4next = 0L;
 //BA.debugLineNum = 37;BA.debugLine="Private btnP5Prev, lblP5Title, taP5Input, kbP5Key";
b4r_main::_btnp5prev = 0L;
b4r_main::_lblp5title = 0L;
b4r_main::_tap5input = 0L;
b4r_main::_kbp5keys = 0L;
b4r_main::_btnp5home = 0L;
 //BA.debugLineNum = 40;BA.debugLine="Private ClickCount As Int = 0";
b4r_main::_clickcount = 0;
 //BA.debugLineNum = 42;BA.debugLine="End Sub";
}
