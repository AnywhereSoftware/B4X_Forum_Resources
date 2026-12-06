/**
* M5StickCPlus2.h
* B4R library rLovyanGFXEx user setting for M5StickC-Plus2 1.14" TFT, w135xh240, driver ST7789v2
* Define: M5STICKCPLUS2, Class: LGFX.
*/

#define LGFX_USE_V1

#include <SPI.h>
#include <LovyanGFX.hpp>

#define LCD_MOSI 15
#define LCD_MISO -1
#define LCD_SCK  13
#define LCD_CS   5
#define LCD_RST  12
#define LCD_DC   14
#define LCD_BL   27

#define POWER_HOLD_PIN 4

class LGFX : public lgfx::LGFX_Device
{
	lgfx::Panel_ST7789 _panel_instance;
	lgfx::Bus_SPI      _bus_instance;
	lgfx::Light_PWM    _light_instance;

	public:
		LGFX(void)
		{
			// Keep device powered on when running on battery
			pinMode(POWER_HOLD_PIN, OUTPUT);
			digitalWrite(POWER_HOLD_PIN, HIGH);

			// Set up bus control.
			{
				auto cfg = _bus_instance.config();

				cfg.spi_host    = SPI2_HOST;    // VSPI_HOST on older ESP-IDF
				cfg.spi_mode    = 0;
				cfg.freq_write  = 40000000;
				cfg.freq_read   = 16000000;
				cfg.spi_3wire   = true;         // ST7789 uses bidirectional SDA (MOSI)
				cfg.use_lock    = true;
				cfg.dma_channel = SPI_DMA_CH_AUTO;
				cfg.pin_sclk    = LCD_SCK;
				cfg.pin_mosi    = LCD_MOSI;
				cfg.pin_miso    = LCD_MISO;
				cfg.pin_dc      = LCD_DC;

				_bus_instance.config(cfg);
				_panel_instance.setBus(&_bus_instance);
			}
			
			// Set the display panel control.
			{
				auto cfg = _panel_instance.config();

				cfg.pin_cs           = LCD_CS;
				cfg.pin_rst          = LCD_RST;
				cfg.pin_busy         = -1;

				// ST7789 has a 240x320 internal frame buffer, cropped to 135x240
				cfg.memory_width     = 240;
				cfg.memory_height    = 320;
				cfg.panel_width      = 135;
				cfg.panel_height     = 240;
				cfg.offset_x         = 52;      // Centers 135px inside 240px width
				cfg.offset_y         = 40;      // Centers 240px inside 320px height
				cfg.offset_rotation  = 0;
				cfg.dummy_read_pixel = 16;
				cfg.dummy_read_bits  = 1;
				cfg.readable         = true;
				cfg.invert           = true;    // Required for M5StickC-Plus2 IPS colors
				cfg.rgb_order        = false;
				cfg.dlen_16bit       = false;
				cfg.bus_shared       = false;

				_panel_instance.config(cfg);
			}

			// Set the backlight control.
			{
				auto cfg = _light_instance.config();

				cfg.pin_bl      = LCD_BL;
				cfg.invert      = false;
				cfg.freq        = 256;          // Low PWM frequency prevents backlight buzz/flicker
				cfg.pwm_channel = 7;

				_light_instance.config(cfg);
				_panel_instance.setLight(&_light_instance);
			}

			// Set the panel to use (No touch instance on M5StickC-Plus2).
			setPanel(&_panel_instance);
		}
};
