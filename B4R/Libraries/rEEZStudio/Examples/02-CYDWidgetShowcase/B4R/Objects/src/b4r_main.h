
#ifndef b4r_main_h
#define b4r_main_h

class b4r_main {
public:

static void initializeProcessGlobals();
static void _appstart();
static void _eez_click(Int _tag);
static void _eez_valuechanged(Int _tag,Int _value);
static void _lcd_touched(ULong _x,ULong _y);
static void _loopeez();
static void _process_globals();
static B4R::Serial* _serial1;
static B4R::B4REEZStudio* _eez;
static B4R::B4RLOVYANGFXEX* _lcd;
static ULong _lblp1title;
static ULong _btnp1click;
static ULong _btnp1toggle;
static ULong _swp1test;
static ULong _ckhp1test;
static ULong _btnp1next;
static ULong _btnp2prev;
static ULong _lblp2title;
static ULong _sldp2val;
static ULong _barp2val;
static ULong _ledp2status;
static ULong _arcp2val;
static ULong _btnp2next;
static ULong _btnp3prev;
static ULong _lblp3title;
static ULong _sclp3gauge;
static ULong _linep3needle;
static ULong _spbp3val;
static ULong _btnp3dec;
static ULong _btnp3inc;
static ULong _btnp3next;
static ULong _btnp4prev;
static ULong _lblp4title;
static ULong _ddp4mode;
static ULong _rolp4room;
static ULong _chtp4sensor;
static ULong _serp4temp;
static ULong _btnp4next;
static ULong _btnp5prev;
static ULong _lblp5title;
static ULong _tap5input;
static ULong _kbp5keys;
static ULong _btnp5home;
static Int _clickcount;
};

#endif