/**
* ESP32_320480_FREENOVE.h
* B4R library rLovyanGFX user setting for the display Freenove ESP32 4.0" TFT (FNK0103S), w320xh480, touch, driver ST7796, FNK0103S
* Define: ESP32_320480_FREENOVE, Class: LGFX.
* 20261203 rwbl
*/

#define LGFX_USE_V1

#include <SPI.h>
#include <LovyanGFX.hpp>

#define LCD_MOSI 13
#define LCD_MISO 12
#define LCD_SCK 14
#define LCD_CS 15
#define LCD_RST 4
#define LCD_DC 2
#define LCD_BL 27

#define TOUCH_IRQ -1
#define TOUCH_CS 33

class LGFX : public lgfx::LGFX_Device
{
	lgfx::Panel_ST7796 _panel_instance;
	lgfx::Bus_SPI _bus_instance;
	lgfx::Touch_XPT2046 _touch_instance;
	lgfx::Light_PWM _light_instance;

	public:
		LGFX(void)
		{
			// Set up SPI bus control (HSPI for Display)
			{
				auto cfg = _bus_instance.config();

				cfg.spi_host	= SPI3_HOST;	// VSPI_HOST (SPI3_HOST) for TFT as shared bus
	
				cfg.spi_mode    = 0;
				cfg.freq_write  = 40000000;     // 40MHz write clock
				cfg.freq_read   = 16000000;
				cfg.spi_3wire   = false;
				cfg.use_lock    = true;
				cfg.dma_channel = 1;
				cfg.pin_sclk    = LCD_SCK;
				cfg.pin_mosi    = LCD_MOSI;
				cfg.pin_miso    = LCD_MISO;
				cfg.pin_dc      = LCD_DC;

				_bus_instance.config(cfg);
				_panel_instance.setBus(&_bus_instance);
			}
			
			// Set the display panel control (ST7796 320x480)
			{
				auto cfg = _panel_instance.config();

				cfg.pin_cs           = LCD_CS;
				cfg.pin_rst          = LCD_RST;
				cfg.pin_busy         = -1;

				cfg.memory_width     = 320;     // ST7796 max width
				cfg.memory_height    = 480;     // ST7796 max height
				cfg.panel_width      = 320;     // Actual displayable width
				cfg.panel_height     = 480;     // Actual displayable height
				cfg.offset_x         = 0;
				cfg.offset_y         = 0;
				cfg.offset_rotation  = 0;
				cfg.dummy_read_pixel = 8;
				cfg.dummy_read_bits  = 1;
				cfg.readable         = true;
				cfg.invert           = false;   // Set to true if colors look inverted
				cfg.rgb_order        = false;   // Set to true if Red and Blue are swapped
				cfg.dlen_16bit       = false;
				cfg.bus_shared       = false;

				_panel_instance.config(cfg);
			}

			// Set the backlight control
			{
				auto cfg = _light_instance.config();

				cfg.pin_bl      = LCD_BL;       // GPIO 27 for Freenove 4.0"
				cfg.invert      = false;
				cfg.freq        = 44100;
				cfg.pwm_channel = 7;

				_light_instance.config(cfg);
				_panel_instance.setLight(&_light_instance);
			}

			// Configure touchscreen control settings (VSPI for XPT2046)
			{
				auto cfg = _touch_instance.config();

				cfg.x_min           = 300;
				cfg.x_max           = 3900;
				cfg.y_min           = 180;
				cfg.y_max           = 3700;
				cfg.pin_int       	= TOUCH_IRQ;
				cfg.bus_shared 		= true;			
				cfg.offset_rotation = 6;        	// Test 0, 2, 4, or 6 if touch axes are flipped

				cfg.spi_host 		= SPI3_HOST;	// VSPI_HOST (SPI3_HOST) for Touch

				cfg.freq            = 1000000;
				cfg.pin_sclk        = LCD_SCK;		// 
				cfg.pin_mosi        = LCD_MOSI;		// 
				cfg.pin_miso        = LCD_MISO;		// 
				cfg.pin_cs          = TOUCH_CS;

				_touch_instance.config(cfg);
				_panel_instance.setTouch(&_touch_instance);
			}

			setPanel(&_panel_instance);
			
		}
};
