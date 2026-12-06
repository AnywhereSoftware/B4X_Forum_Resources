/**
* ESP32_OLED_HELTEC.h
* B4R library rLovyanGFX user setting for Heltec Onboard OLED (SSD1306/SH1106)
* Compatible with Heltec WiFi LoRa 32 V3 / V4 (ESP32-S3)
* 20260629 rwbl
*/

#define LGFX_USE_V1
#include <LovyanGFX.hpp>

// Add the required fonts
using lgfx::fonts::Font0;
using lgfx::fonts::Font2;
using lgfx::fonts::Font4;
using lgfx::fonts::Font6;
using lgfx::fonts::Font7;
using lgfx::fonts::Font8;
using lgfx::fonts::TomThumb;
using lgfx::fonts::FreeMono9pt7b;
using lgfx::fonts::FreeMonoBold9pt7b;
using lgfx::fonts::FreeMono12pt7b;
using lgfx::fonts::FreeMonoBold12pt7b;
using lgfx::fonts::FreeSans9pt7b;
using lgfx::fonts::FreeSansBold9pt7b;
using lgfx::fonts::FreeSans12pt7b;
using lgfx::fonts::FreeSansBold12pt7b;
using lgfx::fonts::FreeSerif12pt7b;
using lgfx::fonts::FreeSerifBold12pt7b;
using lgfx::fonts::FreeSerifBold24pt7b;
using lgfx::fonts::Orbitron_Light_24;
using lgfx::fonts::Orbitron_Light_32;
using lgfx::fonts::Roboto_Thin_24;

// Heltec V3/V4 Default Pin Configurations
#define OLED_SDA 17
#define OLED_SCL 18
#define OLED_RST 21
#define VEXT_PIN 36  // Controls power supply to OLED and LoRa chip

class HeltecOLED : public lgfx::LGFX_Device
{
    lgfx::Panel_SSD1306 _panel_instance; // Switch to Panel_SH1106 if screen is shifted on older V2 boards
    lgfx::Bus_I2C       _bus_instance;

	public:
		HeltecOLED(void)
		{
			// 1. Fire up the Vext line to give power to the OLED
			pinMode(VEXT_PIN, OUTPUT);
			digitalWrite(VEXT_PIN, LOW); // LOW turns Vext ON on Heltec V3 boards

			// 2. Hardware reset sequence for the Heltec display
			pinMode(OLED_RST, OUTPUT);
			digitalWrite(OLED_RST, LOW);
			delay(50); 
			digitalWrite(OLED_RST, HIGH);
			delay(50);

			{ // Bus Configuration
				auto cfg = _bus_instance.config();
				cfg.i2c_port    = 0;          
				cfg.freq_write  = 400000;     
				cfg.freq_read   = 400000; 
				cfg.pin_sda     = OLED_SDA;         
				cfg.pin_scl     = OLED_SCL;         
				cfg.i2c_addr    = 0x3C; 
				_bus_instance.config(cfg);       
				_panel_instance.setBus(&_bus_instance);
			}

			{ // Panel Setup
				auto cfg = _panel_instance.config();
				cfg.pin_cs           =    -1;  
				cfg.pin_rst          =    -1; // Handled manually above to avoid framework conflicts
				cfg.pin_busy         =    -1;  
				cfg.memory_width     =   128;  
				cfg.memory_height    =    64;  
				cfg.panel_width      =   128;  
				cfg.panel_height     =    64;  
				cfg.offset_x         =     0;  
				cfg.offset_y         =     0;  
				cfg.offset_rotation  =     0; // Adjust (0-3) if your display is upside down
				cfg.dummy_read_pixel =     8;  
				cfg.dummy_read_bits  =     1;  
				cfg.readable         = false; 
				cfg.invert           = false;  
				cfg.rgb_order        = false;  
				cfg.dlen_16bit       = false;  
				cfg.bus_shared       = false;  
				_panel_instance.config(cfg);
			}

			setPanel(&_panel_instance);
		}
};
