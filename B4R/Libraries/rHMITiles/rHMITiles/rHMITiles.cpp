/*
 * Library: rHMITiles
 * Brief: Source code.
 */
 
#include "B4RDefines.h"

namespace B4R {

    // =========================================================================
    // Industrial Light Palette
    // =========================================================================

	static const uint32_t HMI_COL_BTN_BG         = 0xCBD5E1; // Tactile Slate-300 button fill
	static const uint32_t HMI_COL_BTN_BORDER     = 0x64748B; // Slate-500 crisp button border
	static const uint32_t HMI_COL_BTN_PRESSED    = 0x94A3B8; // Slate-400 active press fill
	static const uint32_t HMI_COL_BTN_TEXT       = 0x0F172A; // Slate-900 high-contrast button glyph
	static const uint32_t HMI_COL_SP_POINTER     = 0x0F172A; // High-contrast setpoint marker tick
	static const uint32_t HMI_COL_VLV_FILL       = 0x475569; // Neutral dark slate valve indicator
	static const uint32_t HMI_COL_VLV_TRACK      = 0xCBD5E1; // Subdued valve track
    static const uint32_t HMI_COL_ACCENT         = 0x0284C7; // Industrial Blue
    static const uint32_t HMI_COL_ALARM          = 0xDC2626; // Signal Red
    static const uint32_t HMI_COL_CARD_BG_BOT    = 0xF1F5F9; // Soft Cool Gray
    static const uint32_t HMI_COL_CARD_BG_TOP    = 0xF8FAFC; // Crisp Off-White
    static const uint32_t HMI_COL_CARD_BORDER    = 0x94A3B8; // Neutral Slate
    static const uint32_t HMI_COL_INFO           = 0x0369A1; // Deep Industrial Blue
    static const uint32_t HMI_COL_OK             = 0x0F766E; // Muted Teal
    static const uint32_t HMI_COL_SCALE_LINE     = 0x64748B; // Slate 500
    static const uint32_t HMI_COL_SCREEN_BG      = 0xDDE2E8; // Soft Neutral Gray
    static const uint32_t HMI_COL_TEXT_CALM      = 0x334155; // Slate 700
    static const uint32_t HMI_COL_TEXT_INVERSE   = 0xFFFFFF; // Crisp White
    static const uint32_t HMI_COL_TEXT_PRIMARY   = 0x0F172A; // High-Contrast Charcoal
    static const uint32_t HMI_COL_TEXT_SECONDARY = 0x475569; // Dark Slate
    static const uint32_t HMI_COL_TRACK_BG       = 0xE2E8F0; // Light Gray Track
    static const uint32_t HMI_COL_TRACK_BORDER   = 0xCBD5E1; // Muted Track Border
    static const uint32_t HMI_COL_WARN           = 0xD97706; // Amber

    static const int32_t  HMI_CARD_BORDER_WIDTH  = 2;
    static const int32_t  HMI_CARD_RADIUS        = 8;
    static const int32_t  HMI_BAR_RADIUS         = 0;

    // =========================================================================
    // Set labels
    // =========================================================================

    static void setLabelHex(lv_obj_t* lbl, ulong hexColor) {
        if (lbl) lv_obj_set_style_text_color(lbl, lv_color_hex(hexColor), LV_PART_MAIN);
    }

    static void setLabelStr(lv_obj_t* lbl, B4RString* text) {
        if (!lbl || !text || !text->data) return;
        lv_label_set_text(lbl, text->data);
    }

    static void setLabelStr(lv_obj_t* lbl, ArrayByte* text) {
        if (!lbl || !text) return;
        char buf[64];
        uint16_t len = text->length < 63 ? text->length : 63;
        memcpy(buf, text->data, len);
        buf[len] = '\0';
        lv_label_set_text(lbl, buf);
    }

    static B4RString* getLabelStr(lv_obj_t* lbl) {
        const char* txt = lbl ? lv_label_get_text(lbl) : "";
        if (!txt) txt = "";
        size_t len = strlen(txt);
        char* buf = (char*)(StackMemory::buffer + StackMemory::cp);
        StackMemory::cp += len + 1;
        memcpy(buf, txt, len);
        buf[len] = '\0';
        B4RString* str = CreateStackMemoryObject(B4RString);
        str->data = buf;
        return str;
    }

    static void setLabelInt(lv_obj_t* lbl, Int val) {
        if (!lbl) return;
        char buf[16];
        snprintf(buf, sizeof(buf), "%d", (int)val);
        lv_label_set_text(lbl, buf);
    }

	static Int getLabelInt(lv_obj_t* lbl) {
	  if (!lbl) return 0;
	  const char* txt = lv_label_get_text(lbl);
	  return txt ? (Int)atoi(txt) : 0;
	}

	static void setLabelLong(lv_obj_t* lbl, Long val) {
		if (!lbl) return;
		char buf[16];
		snprintf(buf, sizeof(buf), "%ld", (long)val);
		lv_label_set_text(lbl, buf);
	}

	static Long getLabelLong(lv_obj_t* lbl) {
		if (!lbl) return 0;
		const char* txt = lv_label_get_text(lbl);
		return txt ? (Long)atol(txt) : 0;
	}
	
    // =========================================================================
    // Internal Recursive Child Finders (Matches Exact screens.h Order)
    // =========================================================================

    static lv_obj_t* findNthByClass(lv_obj_t* root, const lv_obj_class_t* targetClass, int targetIdx, int* curIdx) {
        if (!root) return nullptr;
        uint32_t cnt = lv_obj_get_child_cnt(root);
        for (uint32_t i = 0; i < cnt; i++) {
            lv_obj_t* child = lv_obj_get_child(root, i);
            if (lv_obj_get_class(child) == targetClass) {
                if (*curIdx == targetIdx) return child;
                (*curIdx)++;
            }
            lv_obj_t* found = findNthByClass(child, targetClass, targetIdx, curIdx);
            if (found) return found;
        }
        return nullptr;
    }

    static lv_obj_t* getNthPanel(lv_obj_t* root, int idx) {
        int cur = 0;
        return findNthByClass(root, &lv_obj_class, idx, &cur);
    }

    static lv_obj_t* getNthLabel(lv_obj_t* root, int idx) {
        int cur = 0;
        return findNthByClass(root, &lv_label_class, idx, &cur);
    }

    static lv_obj_t* getNthBar(lv_obj_t* root, int idx) {
        int cur = 0;
        return findNthByClass(root, &lv_bar_class, idx, &cur);
    }

	static lv_obj_t* getNthArc(lv_obj_t* root, int idx) {
		int cur = 0;
		return findNthByClass(root, &lv_arc_class, idx, &cur);
	}

	static lv_obj_t* getNthSpinbox(lv_obj_t* root, int idx) {
	  int cur = 0;
	  return findNthByClass(root, &lv_spinbox_class, idx, &cur);
	}

	static lv_obj_t* getNthChart(lv_obj_t* root, int idx) {
	  int cur = 0;
	  return findNthByClass(root, &lv_chart_class, idx, &cur);
	}

	static lv_obj_t* getNthSwitch(lv_obj_t* root, int idx) {
	  int cur = 0;
	  return findNthByClass(root, &lv_switch_class, idx, &cur);
	}

	static lv_obj_t* getNthRoller(lv_obj_t* root, int idx) {
	  int cur = 0;
	  return findNthByClass(root, &lv_roller_class, idx, &cur);
	}

    static lv_obj_t* getNthSlider(lv_obj_t* root, int idx) {
        int cur = 0;
        return findNthByClass(root, &lv_slider_class, idx, &cur);
    }

	static lv_obj_t* getNthButton(lv_obj_t* root, int idx) {
        int cur = 0;
        return findNthByClass(root, &lv_button_class, idx, &cur);
    }

    static lv_obj_t* getNthLed(lv_obj_t* root, uint8_t n) {
        if (!root) return nullptr;
        uint8_t count = 0;
        uint32_t childCnt = lv_obj_get_child_count(root);
        for (uint32_t i = 0; i < childCnt; i++) {
            lv_obj_t* child = lv_obj_get_child(root, i);
            if (lv_obj_check_type(child, &lv_led_class)) {
                if (count == n) return child;
                count++;
            }
        }
        return nullptr;
    }
	
    // =========================================================================
    // Internal Collor Conversion 16-Bit (rLovyanEx) to 24-Bit
    // =========================================================================

	static lv_color_t toLvColor(ulong col) {
		return lv_color_hex(col & 0x00FFFFFF);
	}
	
    // =========================================================================
    // Styling
    // =========================================================================

    static void styleCard(lv_obj_t* pnl, ulong borderCol = HMI_COL_CARD_BORDER) {
        if (!pnl) return;
        lv_obj_set_scrollbar_mode(pnl, LV_SCROLLBAR_MODE_OFF);
        lv_obj_set_scrollable(pnl, false);

        lv_obj_t* root = lv_obj_get_parent(pnl);
        if (root) {
            lv_obj_set_scrollbar_mode(root, LV_SCROLLBAR_MODE_OFF);
            lv_obj_set_scrollable(root, false);
        }

        lv_obj_set_style_bg_color(pnl, lv_color_hex(HMI_COL_CARD_BG_TOP), LV_PART_MAIN);
        lv_obj_set_style_bg_grad_color(pnl, lv_color_hex(HMI_COL_CARD_BG_BOT), LV_PART_MAIN);
        lv_obj_set_style_bg_grad_dir(pnl, LV_GRAD_DIR_VER, LV_PART_MAIN);
        lv_obj_set_style_bg_opa(pnl, LV_OPA_COVER, LV_PART_MAIN);
        lv_obj_set_style_radius(pnl, HMI_CARD_RADIUS, LV_PART_MAIN);

        if (borderCol == 0) {
            lv_obj_set_style_border_width(pnl, 0, LV_PART_MAIN);
            lv_obj_set_style_border_opa(pnl, LV_OPA_TRANSP, LV_PART_MAIN);
        } else {
            lv_obj_set_style_border_color(pnl, toLvColor(borderCol), LV_PART_MAIN);
            lv_obj_set_style_border_width(pnl, HMI_CARD_BORDER_WIDTH, LV_PART_MAIN);
            lv_obj_set_style_border_opa(pnl, LV_OPA_COVER, LV_PART_MAIN);
        }
    }

    // Standard 3-label card layout: 0=Title (secondary), 1=Value (primary), 2=Sub (secondary)
    static void styleCardTitleValueSub(lv_obj_t* root) {
        if (!root) return;
        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_PRIMARY);
        setLabelHex(getNthLabel(root, 2), HMI_COL_TEXT_SECONDARY);
    }

    // Standard 2-label card layout: 0=Title (secondary), 1=Sub (secondary)
    static void styleCardTitleSub(lv_obj_t* root) {
        if (!root) return;
        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY);
    }

    static void styleSquareBar(lv_obj_t* bar, ulong fillCol) {
        if (!bar) return;
        lv_obj_set_style_bg_color(bar, lv_color_hex(HMI_COL_TRACK_BG), LV_PART_MAIN);
        lv_obj_set_style_bg_opa(bar, LV_OPA_COVER, LV_PART_MAIN);
        lv_obj_set_style_border_color(bar, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
        lv_obj_set_style_border_width(bar, 1, LV_PART_MAIN);
        lv_obj_set_style_radius(bar, HMI_BAR_RADIUS, LV_PART_MAIN);
        lv_obj_set_style_pad_all(bar, 0, LV_PART_MAIN);

        lv_obj_set_style_bg_color(bar, toLvColor(fillCol), LV_PART_INDICATOR);
        lv_obj_set_style_bg_opa(bar, LV_OPA_COVER, LV_PART_INDICATOR);
        lv_obj_set_style_radius(bar, HMI_BAR_RADIUS, LV_PART_INDICATOR);
    }

    static lv_obj_t* ensureInnerFill(lv_obj_t* track, ulong fillCol) {
        if (!track) return nullptr;
        lv_obj_set_style_bg_color(track, lv_color_hex(HMI_COL_TRACK_BG), LV_PART_MAIN);
        lv_obj_set_style_bg_opa(track, LV_OPA_COVER, LV_PART_MAIN);
        lv_obj_set_style_border_color(track, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
        lv_obj_set_style_border_width(track, 1, LV_PART_MAIN);
        lv_obj_set_style_radius(track, HMI_BAR_RADIUS, LV_PART_MAIN);
        lv_obj_set_style_pad_all(track, 0, LV_PART_MAIN);
        lv_obj_set_scrollable(track, false);

        lv_obj_t* fill = lv_obj_get_child(track, 0);
        if (!fill) {
            fill = lv_obj_create(track);
            lv_obj_remove_style_all(fill);
        }
        lv_obj_set_style_bg_color(fill, toLvColor(fillCol), LV_PART_MAIN);
        lv_obj_set_style_bg_opa(fill, LV_OPA_COVER, LV_PART_MAIN);
        return fill;
    }

    // Maps eez.SYM_* Byte constants from rEEZStudio to LVGL exact FontAwesome UTF-8 symbols
    static const char* mapLVGLSymbol(Byte sym) {
        switch ((uint8_t)sym) {
            case 0x00: return LV_SYMBOL_AUDIO;
            case 0x01: return LV_SYMBOL_VIDEO;
            case 0x02: return LV_SYMBOL_LIST;
            case 0x03: return LV_SYMBOL_OK;
            case 0x04: return LV_SYMBOL_CLOSE;
            case 0x05: return LV_SYMBOL_POWER;
            case 0x06: return LV_SYMBOL_SETTINGS;
            case 0x07: return LV_SYMBOL_HOME;
            case 0x08: return LV_SYMBOL_DOWNLOAD;
            case 0x09: return LV_SYMBOL_DRIVE;
            case 0x0A: return LV_SYMBOL_REFRESH;
            case 0x0B: return LV_SYMBOL_MUTE;
            case 0x0C: return LV_SYMBOL_VOLUME_MID;
            case 0x0D: return LV_SYMBOL_VOLUME_MAX;
            case 0x0E: return LV_SYMBOL_IMAGE;
            case 0x0F: return LV_SYMBOL_TINT;
            case 0x10: return LV_SYMBOL_PREV;
            case 0x11: return LV_SYMBOL_PLAY;
            case 0x12: return LV_SYMBOL_PAUSE;
            case 0x13: return LV_SYMBOL_STOP;
            case 0x14: return LV_SYMBOL_NEXT;
            case 0x15: return LV_SYMBOL_EJECT;
            case 0x16: return LV_SYMBOL_LEFT;
            case 0x17: return LV_SYMBOL_RIGHT;
            case 0x18: return LV_SYMBOL_PLUS;
            case 0x19: return LV_SYMBOL_MINUS;
            case 0x1A: return LV_SYMBOL_EYE_OPEN;
            case 0x1B: return LV_SYMBOL_EYE_CLOSE;
            case 0x1C: return LV_SYMBOL_WARNING;
            case 0x1D: return LV_SYMBOL_SHUFFLE;
            case 0x1E: return LV_SYMBOL_UP;
            case 0x1F: return LV_SYMBOL_DOWN;
            case 0x20: return LV_SYMBOL_LOOP;
            case 0x21: return LV_SYMBOL_DIRECTORY;
            case 0x22: return LV_SYMBOL_UPLOAD;
            case 0x23: return LV_SYMBOL_CALL;
            case 0x24: return LV_SYMBOL_CUT;
            case 0x25: return LV_SYMBOL_COPY;
            case 0x26: return LV_SYMBOL_CHARGE;
            case 0x27: return LV_SYMBOL_PASTE;
            case 0x28: return LV_SYMBOL_BELL;
            case 0x29: return LV_SYMBOL_KEYBOARD;
            case 0x2A: return LV_SYMBOL_GPS;
            case 0x2B: return LV_SYMBOL_FILE;
            case 0x2C: return LV_SYMBOL_WIFI;
            case 0x2D: return LV_SYMBOL_BATTERY_FULL;
            case 0x2E: return LV_SYMBOL_BATTERY_3;
            case 0x2F: return LV_SYMBOL_BATTERY_2;
            case 0x30: return LV_SYMBOL_BATTERY_1;
            case 0x31: return LV_SYMBOL_BATTERY_EMPTY;
            case 0x32: return LV_SYMBOL_USB;
            case 0x33: return LV_SYMBOL_BLUETOOTH;
            case 0x34: return LV_SYMBOL_TRASH;
            case 0x35: return LV_SYMBOL_EDIT;
            case 0x36: return LV_SYMBOL_BACKSPACE;
            case 0x37: return LV_SYMBOL_SD_CARD;
            case 0x38: return LV_SYMBOL_NEW_LINE;
            default:   return "";
        }
    }

	// =========================================================================
    // INITIALIZE
    // =========================================================================
    
    void B4RHMITiles::Initialize() {
		// Ready
    }

	// =========================================================================
    // Generic Tile Helpers
    // =========================================================================
    
	void B4RHMITiles::SetBorder(ulong tileHandle, ulong borderColor) {
        lv_obj_t* pnl = getNthPanel((lv_obj_t*)tileHandle, 0);
        if (pnl) {
            lv_obj_set_style_border_color(pnl, toLvColor(borderColor), LV_PART_MAIN | LV_STATE_DEFAULT);
        }
    }

    void B4RHMITiles::SetTitle(ulong tileHandle, B4RString* title) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        // Spinbox owns internal label 0, so its title label is index 1
        int titleIdx = getNthSpinbox(root, 0) ? 1 : 0;
        setLabelStr(getNthLabel(root, titleIdx), title);
    }

    void B4RHMITiles::SetSub(ulong tileHandle, B4RString* sub) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        // 3-label cards (and Spinbox) put Sub at index 2; 2-label cards put Sub at index 1
        lv_obj_t* lblSub = getNthLabel(root, 2);
        if (!lblSub) lblSub = getNthLabel(root, 1);
        setLabelStr(lblSub, sub);
    }

	void B4RHMITiles::SetValue(ULong tileHandle, Long val) {
		lv_obj_t* root = (lv_obj_t*)tileHandle;
		if (!root) return;

		if (getNthSlider(root, 0)) {
			SliderCardSetValue(tileHandle, val);
		} else if (getNthSpinbox(root, 0)) {
			SpinboxSetValue(tileHandle, val);
		} else if (lv_obj_t* arc = getNthArc(root, 0)) {
			lv_arc_set_value(arc, (int32_t)val);
			setLabelLong(getNthLabel(root, 1), val);
		} else if (getNthChart(root, 0)) {
			TrendChartAddValue(tileHandle, val);
		} else if (getNthSwitch(root, 0)) {
			SwitchCardSetState(tileHandle, val != 0);
		} else if (getNthRoller(root, 0)) {
			ListBoxSetSelectedIndex(tileHandle, val);
		} else if (getNthLabel(root, 2)) {
			// SensorReadout (3 labels: 0=Title, 1=Value, 2=Sub)
			setLabelLong(getNthLabel(root, 1), val);
		} else if (lv_obj_check_type(root, &lv_label_class)) {
			setLabelLong(root, val);
		}
	}

	Long B4RHMITiles::GetValue(ULong tileHandle) {
		lv_obj_t* root = (lv_obj_t*)tileHandle;
		if (!root) return 0;

		if (getNthSlider(root, 0)) {
			return SliderCardGetValue(tileHandle);
		} else if (getNthSpinbox(root, 0)) {
			return SpinboxGetValue(tileHandle);
		} else if (getNthArc(root, 0)) {
			return GaugeGetValue(tileHandle);
		} else if (getNthSwitch(root, 0)) {
			return SwitchCardGetState(tileHandle) ? 1 : 0;
		} else if (getNthRoller(root, 0)) {
			return ListBoxGetSelectedIndex(tileHandle);
		} else if (getNthLabel(root, 2)) {
			// SensorReadout or AlarmBanner (if AlarmBanner has user_data state, return it; otherwise parse label 1)
			Int stateVal = (Int)(intptr_t)lv_obj_get_user_data(root);
			if (stateVal != 0) return stateVal;
			return SensorReadoutGetValue(tileHandle);
		}
		return 0;
	}

	void B4RHMITiles::SetText(ULong handle, Int index, B4RString* text) {
		lv_obj_t* root = (lv_obj_t*)handle;
		if (!root) return;

		if (lv_obj_check_type(root, &lv_label_class)) {
			setLabelStr(root, text);
		} else {
			setLabelStr(getNthLabel(root, index), text);
		}
	}

	// =========================================================================
	// Screen Capture Utility (Zero Extra RAM Row-by-Row Serial BMP Stream)
	// =========================================================================

	static uint32_t s_snap_expected_w = 0;

	static void hmi_snap_flush_cb(lv_display_t* disp, const lv_area_t* area, uint8_t* px_map) {
		uint32_t w = lv_area_get_width(area);
		uint32_t h = lv_area_get_height(area);
		::Serial.write(px_map, w * h * 2);
		lv_display_flush_ready(disp);
	}

	void B4RHMITiles::TakeScreenshot() {
		lv_display_t* disp = lv_display_get_default();
		if (!disp) return;

		uint32_t w = lv_display_get_horizontal_resolution(disp);
		uint32_t h = lv_display_get_vertical_resolution(disp);

		uint32_t imgSize = w * h * 2;
		uint32_t fileSize = 66 + imgSize;

		uint8_t bmpHdr[66] = {0};
		bmpHdr[0] = 'B'; bmpHdr[1] = 'M';
		
		*(uint32_t*)&bmpHdr[2]  = fileSize;
		*(uint32_t*)&bmpHdr[10] = 66;
		*(uint32_t*)&bmpHdr[14] = 40;
		*(int32_t*)&bmpHdr[18]  = (int32_t)w;
		*(int32_t*)&bmpHdr[22]  = -(int32_t)h; // Negative = top-down
		*(uint16_t*)&bmpHdr[26] = 1;
		*(uint16_t*)&bmpHdr[28] = 16;          // 16-bit RGB565
		*(uint32_t*)&bmpHdr[30] = 3;           // BI_BITFIELDS
		*(uint32_t*)&bmpHdr[34] = imgSize;
		*(uint32_t*)&bmpHdr[54] = 0xF800;
		*(uint32_t*)&bmpHdr[58] = 0x07E0;
		*(uint32_t*)&bmpHdr[62] = 0x001F;

		s_snap_expected_w = w;

		lv_display_flush_cb_t origFlush = lv_display_get_flush_cb(disp);
		lv_display_set_flush_cb(disp, hmi_snap_flush_cb);

		::Serial.println("\n===BMP_START===");
		::Serial.write(bmpHdr, 66);

		lv_obj_invalidate(lv_screen_active());
		lv_refr_now(disp);

		::Serial.println("\n===BMP_END===");
		::Serial.flush();

		lv_display_set_flush_cb(disp, origFlush);
		s_snap_expected_w = 0;
	}
    
    // =========================================================================
    // 1. SensorReadout (Panels: 0=sro_pnl_bg | Labels: 0=icon, 1=title, 2=value, 3=sub)
    // =========================================================================

    // Styles the SensorReadout card border, optional symbol icon, and text colors.
    void B4RHMITiles::SensorReadoutStyle(ulong tileHandle, ulong borderColor, Byte symIcon) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

		lv_obj_add_flag(root, LV_OBJ_FLAG_CLICKABLE);

		// Get panel and set clickable option
		lv_obj_t* pnl = getNthPanel(root, 0);
        if (pnl) {
			styleCard(pnl, borderColor);
            lv_obj_add_flag(pnl, LV_OBJ_FLAG_CLICKABLE);
            lv_obj_add_flag(pnl, LV_OBJ_FLAG_EVENT_BUBBLE);
        }

		lv_obj_t* lblIcon = getNthLabel(root, 0);
        if (lblIcon) {
            if (symIcon <= 0x38) {
                lv_obj_remove_flag(lblIcon, LV_OBJ_FLAG_HIDDEN);
                lv_label_set_text(lblIcon, mapLVGLSymbol(symIcon));
                lv_obj_set_style_text_color(lblIcon, toLvColor(borderColor), LV_PART_MAIN);
            } else {
                lv_obj_add_flag(lblIcon, LV_OBJ_FLAG_HIDDEN);
            }
        }
		
		setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY); // Title
        setLabelHex(getNthLabel(root, 2), HMI_COL_TEXT_PRIMARY);   // Value
        setLabelHex(getNthLabel(root, 3), HMI_COL_TEXT_SECONDARY); // Sub
	}

    void B4RHMITiles::SensorReadoutSetTitle(ulong tileHandle, B4RString* title) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), title);
    }

    void B4RHMITiles::SensorReadoutSetValue(ulong tileHandle, B4RString* value) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 2), value);
    }

    void B4RHMITiles::SensorReadoutSetSub(ulong tileHandle, B4RString* sub) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 3), sub);
    }

	// SensorReadout Getter
	Int B4RHMITiles::SensorReadoutGetValue(ulong tileHandle) {
	  return getLabelInt(getNthLabel((lv_obj_t*)tileHandle, 2));
	}

    // =========================================================================
    // 2. DeviationBar (Panels: 0=bg, 1=dev_pnl_dev, 2=dev_pnl_dev_ind | Labels: 0..5 + Title:6,Sub:7)
    // =========================================================================

    void B4RHMITiles::DeviationBarStyle(ulong tileHandle, ulong borderColor, ulong colOk) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        styleCard(getNthPanel(root, 0), borderColor);

        lv_obj_t* barDev = getNthBar(root, 0);
        if (barDev) {
            styleSquareBar(barDev, colOk);
            lv_bar_set_mode(barDev, LV_BAR_MODE_SYMMETRICAL);
        }

        lv_obj_t* pnlInd = getNthPanel(root, 1);
        if (pnlInd) {
            if (barDev) {
                lv_obj_update_layout(root);
                lv_obj_set_y(pnlInd, lv_obj_get_y(barDev));
                lv_obj_set_height(pnlInd, lv_obj_get_height(barDev));
            }
            lv_obj_set_style_bg_color(pnlInd, lv_color_hex(HMI_COL_TEXT_PRIMARY), LV_PART_MAIN);
            lv_obj_set_style_bg_opa(pnlInd, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_border_width(pnlInd, 0, LV_PART_MAIN);
            lv_obj_set_style_radius(pnlInd, 0, LV_PART_MAIN);
        }

        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 2), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 3), HMI_COL_TEXT_PRIMARY);
        setLabelHex(getNthLabel(root, 4), HMI_COL_TEXT_PRIMARY);
        if (getNthLabel(root, 5)) {
            lv_obj_set_style_text_color(getNthLabel(root, 5), toLvColor(colOk), LV_PART_MAIN);
        }
    }

    void B4RHMITiles::DeviationBarSetValues(ulong tileHandle, Int pv, Int sp, Int dev, Int maxDev, Int warnDev, Int alarmDev, ulong colOk, ulong colWarn, ulong colAlarm) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root || maxDev <= 0) return;

        Int clamped = dev;
        if (clamped > maxDev) clamped = maxDev;
        if (clamped < -maxDev) clamped = -maxDev;
        Int absDev = (clamped < 0) ? -clamped : clamped;

        ulong col = colOk;
        if (absDev >= alarmDev) col = colAlarm;
        else if (absDev >= warnDev) col = colWarn;

        lv_obj_t* barDev = getNthBar(root, 0);
        if (barDev) {
            lv_bar_set_mode(barDev, LV_BAR_MODE_SYMMETRICAL);
            lv_bar_set_range(barDev, -maxDev, maxDev);
            lv_obj_set_style_bg_color(barDev, lv_color_hex(col), LV_PART_INDICATOR);
            lv_bar_set_value(barDev, clamped, LV_ANIM_OFF);
        }

        setLabelInt(getNthLabel(root, 3), pv);
        setLabelInt(getNthLabel(root, 4), sp);
        lv_obj_t* lblDev = getNthLabel(root, 5);
        setLabelInt(lblDev, dev);
        setLabelHex(lblDev, col);
    }

	// DeviationBar Getters (Labels: 3=pv, 4=sp_val, 5=dev_val)
	Int B4RHMITiles::DeviationBarGetPV(ulong tileHandle) {
	  return getLabelInt(getNthLabel((lv_obj_t*)tileHandle, 3));
	}

	Int B4RHMITiles::DeviationBarGetSP(ulong tileHandle) {
	  return getLabelInt(getNthLabel((lv_obj_t*)tileHandle, 4));
	}

	Int B4RHMITiles::DeviationBarGetDev(ulong tileHandle) {
	  return getLabelInt(getNthLabel((lv_obj_t*)tileHandle, 5));
	}

    void B4RHMITiles::DeviationBarSetTitle(ulong tileHandle, B4RString* title) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 6), title);
    }

	// Sets PV
    void B4RHMITiles::DeviationBarSetValue(ulong tileHandle, B4RString* value) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 3), value);
    }

    void B4RHMITiles::DeviationBarSetSub(ulong tileHandle, B4RString* sub) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 7), sub);
    }

	// DeviationBar Getter
	Int B4RHMITiles::DeviationBarGetValue(ulong tileHandle) {
	  return getLabelInt(getNthLabel((lv_obj_t*)tileHandle, 3));
	}


	// =========================================================================
	// 3. PIDFaceplate (Panels: 0=bg, 1=pid_pnl_pv_bar, 2=pid_pnl_pv_bar_ind | Bar: 0=vlv | Labels: 0..7)
	// =========================================================================

    // PIDFaceplate Geometry & Threshold Constants
    static const int32_t PID_BAR_SCALE          = 10;
    static const int32_t PID_VLV_BAR_HEIGHT     = 6;
    static const int32_t PID_VLV_BAR_RADIUS     = 2;
    static const int32_t PID_SP_PTR_WIDTH       = 38;
    static const int32_t PID_SP_PTR_HEIGHT      = 3;
    static const int32_t PID_SP_PTR_RADIUS      = 1;
    static const int32_t PID_BTN_COUNT          = 2;
    static const int32_t PID_BTN_BORDER_W       = 1;
    static const int32_t PID_BTN_RADIUS         = 6;
    static const int32_t PID_BAR_MIN_VALID_H    = 4;
    static const int32_t PID_BAR_BORDER_INSET   = 1;
    static const int32_t PID_BAR_BORDER_TOTAL   = 2;
    static const Int     PID_VLV_MIN_PCT        = 0;
    static const Int     PID_VLV_MAX_PCT        = 100;
    static const float   PID_DEV_WARN_THRESH    = 0.8f;
    static const float   PID_DEV_ALARM_THRESH   = 2.0f;

    // PIDFaceplate Widget Indices
    static const int PID_IDX_PNL_BG         = 0;
    static const int PID_IDX_PNL_SP_IND     = 1;
    static const int PID_IDX_BAR_PV         = 0;
    static const int PID_IDX_BAR_VLV        = 1;
    static const int PID_IDX_LBL_PV_TAG     = 0;
    static const int PID_IDX_LBL_PV         = 1;
    static const int PID_IDX_LBL_SP_TAG     = 2;
    static const int PID_IDX_LBL_SP         = 3;
    static const int PID_IDX_LBL_DEV_TAG    = 4;
    static const int PID_IDX_LBL_DEV        = 5;
    static const int PID_IDX_LBL_VLV_TAG    = 6;
    static const int PID_IDX_LBL_VLV        = 7;
    static const int PID_IDX_LBL_TITLE      = 10;
    static const int PID_IDX_LBL_SUB        = 11;

    static void setLabelFloat1(lv_obj_t* lbl, float val) {
        if (!lbl) return;
        char buf[16];
        snprintf(buf, sizeof(buf), "%.1f", (double)val);
        lv_label_set_text(lbl, buf);
    }

    static float getLabelFloat(lv_obj_t* lbl) {
        if (!lbl) return 0.0f;
        const char* txt = lv_label_get_text(lbl);
        return txt ? (float)atof(txt) : 0.0f;
    }

    static void setLabelPct(lv_obj_t* lbl, Int pct) {
        if (!lbl) return;
        char buf[12];
        snprintf(buf, sizeof(buf), "%d%%", (int)pct);
        lv_label_set_text(lbl, buf);
    }

    void B4RHMITiles::PIDFaceplateStyle(ulong tileHandle, ulong borderColor, ulong colOk, ulong colSp) {
        (void)colSp;
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        styleCard(getNthPanel(root, PID_IDX_PNL_BG), borderColor);
        styleSquareBar(getNthBar(root, PID_IDX_BAR_PV), colOk);

        // Subdued neutral valve bar
        lv_obj_t* barVlv = getNthBar(root, PID_IDX_BAR_VLV);
        if (barVlv) {
            lv_obj_set_height(barVlv, PID_VLV_BAR_HEIGHT);
            lv_obj_set_style_radius(barVlv, PID_VLV_BAR_RADIUS, LV_PART_MAIN);
            lv_obj_set_style_radius(barVlv, PID_VLV_BAR_RADIUS, LV_PART_INDICATOR);
            lv_obj_set_style_bg_color(barVlv, toLvColor(HMI_COL_VLV_TRACK), LV_PART_MAIN);
            lv_obj_set_style_bg_opa(barVlv, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_bg_color(barVlv, toLvColor(HMI_COL_VLV_FILL), LV_PART_INDICATOR);
            lv_obj_set_style_bg_grad_dir(barVlv, LV_GRAD_DIR_NONE, LV_PART_INDICATOR);
        }

        // Setpoint marker pointer
        lv_obj_t* pnlInd = getNthPanel(root, PID_IDX_PNL_SP_IND);
        if (pnlInd) {
            lv_obj_set_size(pnlInd, PID_SP_PTR_WIDTH, PID_SP_PTR_HEIGHT);
            lv_obj_set_style_bg_color(pnlInd, toLvColor(HMI_COL_SP_POINTER), LV_PART_MAIN);
            lv_obj_set_style_bg_opa(pnlInd, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_border_width(pnlInd, 0, LV_PART_MAIN);
            lv_obj_set_style_radius(pnlInd, PID_SP_PTR_RADIUS, LV_PART_MAIN);
        }

        // Tactile +/- buttons
        for (int b = 0; b < PID_BTN_COUNT; b++) {
            lv_obj_t* btn = getNthButton(root, b);
            if (btn) {
                lv_obj_set_style_bg_color(btn, toLvColor(HMI_COL_BTN_BG), LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_bg_color(btn, toLvColor(HMI_COL_BTN_PRESSED), LV_PART_MAIN | LV_STATE_PRESSED);
                lv_obj_set_style_border_color(btn, toLvColor(HMI_COL_BTN_BORDER), LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_border_width(btn, PID_BTN_BORDER_W, LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_radius(btn, PID_BTN_RADIUS, LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_shadow_width(btn, 0, LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_text_color(btn, toLvColor(HMI_COL_BTN_TEXT), LV_PART_MAIN | LV_STATE_DEFAULT);
            }
        }

        setLabelHex(getNthLabel(root, PID_IDX_LBL_PV_TAG), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_PV), HMI_COL_TEXT_PRIMARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_SP_TAG), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_SP), HMI_COL_TEXT_PRIMARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_DEV_TAG), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_DEV), colOk);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_VLV_TAG), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_VLV), HMI_COL_TEXT_PRIMARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_TITLE), HMI_COL_TEXT_PRIMARY);
        setLabelHex(getNthLabel(root, PID_IDX_LBL_SUB), HMI_COL_TEXT_SECONDARY);
    }

    void B4RHMITiles::PIDFaceplateSetTitle(ulong tileHandle, B4RString* title) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, PID_IDX_LBL_TITLE), title);
    }

    void B4RHMITiles::PIDFaceplateSetSub(ulong tileHandle, B4RString* sub) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, PID_IDX_LBL_SUB), sub);
    }

    void B4RHMITiles::PIDFaceplateSetPV(ulong tileHandle, float pv, float minVal, float maxVal) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root || maxVal <= minVal) return;

        float pvClamped = pv < minVal ? minVal : (pv > maxVal ? maxVal : pv);
        lv_obj_t* barPv = getNthBar(root, PID_IDX_BAR_PV);
        if (barPv) {
            lv_bar_set_mode(barPv, LV_BAR_MODE_NORMAL);
            lv_bar_set_range(barPv, (int32_t)(minVal * PID_BAR_SCALE), (int32_t)(maxVal * PID_BAR_SCALE));
            lv_bar_set_value(barPv, (int32_t)(pvClamped * PID_BAR_SCALE), LV_ANIM_OFF);
        }
        setLabelFloat1(getNthLabel(root, PID_IDX_LBL_PV), pv);
    }

    void B4RHMITiles::PIDFaceplateSetSP(ulong tileHandle, float sp, float minVal, float maxVal) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root || maxVal <= minVal) return;

        float spClamped = sp < minVal ? minVal : (sp > maxVal ? maxVal : sp);
        lv_obj_t* barPv  = getNthBar(root, PID_IDX_BAR_PV);
        lv_obj_t* pnlInd = getNthPanel(root, PID_IDX_PNL_SP_IND);
        if (barPv && pnlInd) {
            int32_t barH = lv_obj_get_style_height(barPv, LV_PART_MAIN);
            if (barH <= PID_BAR_MIN_VALID_H) {
                lv_obj_update_layout(root);
                barH = lv_obj_get_height(barPv);
            }
            int32_t innerH = barH - PID_BAR_BORDER_TOTAL;
            int32_t spOffset = (int32_t)(((spClamped - minVal) * (float)innerH) / (maxVal - minVal));
            lv_obj_align_to(pnlInd, barPv, LV_ALIGN_BOTTOM_MID, 0, -(PID_BAR_BORDER_INSET + spOffset));
        }
        setLabelFloat1(getNthLabel(root, PID_IDX_LBL_SP), sp);
    }

    void B4RHMITiles::PIDFaceplateSetDEV(ulong tileHandle, float dev) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        float absDev = (dev < 0.0f) ? -dev : dev;
        ulong col = (absDev >= PID_DEV_ALARM_THRESH) ? HMI_COL_ALARM : ((absDev >= PID_DEV_WARN_THRESH) ? HMI_COL_WARN : HMI_COL_OK);

        lv_obj_t* barPv = getNthBar(root, PID_IDX_BAR_PV);
        if (barPv) {
            lv_obj_set_style_bg_color(barPv, lv_color_hex(col), LV_PART_INDICATOR);
        }

        lv_obj_t* lblDev = getNthLabel(root, PID_IDX_LBL_DEV);
        setLabelFloat1(lblDev, dev);
        setLabelHex(lblDev, col);
    }

    void B4RHMITiles::PIDFaceplateSetValve(ulong tileHandle, Int valvePct) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        Int vlvClamped = valvePct < PID_VLV_MIN_PCT ? PID_VLV_MIN_PCT : (valvePct > PID_VLV_MAX_PCT ? PID_VLV_MAX_PCT : valvePct);
        lv_obj_t* barVlv = getNthBar(root, PID_IDX_BAR_VLV);
        if (barVlv) lv_bar_set_value(barVlv, vlvClamped, LV_ANIM_OFF);
        setLabelPct(getNthLabel(root, PID_IDX_LBL_VLV), vlvClamped);
    }

    void B4RHMITiles::PIDFaceplateSetValues(ulong tileHandle, float pv, float sp, float dev, Int valvePct, float minVal, float maxVal) {
        PIDFaceplateSetPV(tileHandle, pv, minVal, maxVal);
        PIDFaceplateSetSP(tileHandle, sp, minVal, maxVal);
        PIDFaceplateSetDEV(tileHandle, dev);
        PIDFaceplateSetValve(tileHandle, valvePct);
    }

    float B4RHMITiles::PIDFaceplateGetPV(ulong tileHandle) {
        return getLabelFloat(getNthLabel((lv_obj_t*)tileHandle, PID_IDX_LBL_PV));
    }

    float B4RHMITiles::PIDFaceplateGetSP(ulong tileHandle) {
        return getLabelFloat(getNthLabel((lv_obj_t*)tileHandle, PID_IDX_LBL_SP));
    }

    float B4RHMITiles::PIDFaceplateGetDEV(ulong tileHandle) {
        return getLabelFloat(getNthLabel((lv_obj_t*)tileHandle, PID_IDX_LBL_DEV));
    }

    Int B4RHMITiles::PIDFaceplateGetValve(ulong tileHandle) {
        return getLabelInt(getNthLabel((lv_obj_t*)tileHandle, PID_IDX_LBL_VLV));
    }

	// =========================================================================
	// 4. Gauge (Panels: 0=gag_pnl_bg | Arc: 0=gag_arc_val | Labels: 0=title, 1=value, 2=unit)
	// =========================================================================

    void B4RHMITiles::GaugeStyle(ulong tileHandle, ulong borderColor, ulong arcColor) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        styleCard(getNthPanel(root, 0), borderColor);

        lv_obj_t* arc = getNthArc(root, 0);
        if (arc) {
            lv_obj_remove_style(arc, NULL, LV_PART_KNOB); // Hide interactive slider knob
            lv_obj_set_clickable(arc, false);
            lv_obj_set_style_arc_color(arc, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
            lv_obj_set_style_arc_width(arc, 10, LV_PART_MAIN);
            lv_obj_set_style_arc_color(arc, toLvColor(arcColor), LV_PART_INDICATOR);
            lv_obj_set_style_arc_width(arc, 10, LV_PART_INDICATOR);
        }

        styleCardTitleValueSub(root);
    }

	void B4RHMITiles::GaugeSetTitle(ulong tileHandle, B4RString* title) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
	}

	void B4RHMITiles::GaugeSetValue(ulong tileHandle, Int val, Int minVal, Int maxVal, ulong arcColor) {
	  lv_obj_t* root = (lv_obj_t*)tileHandle;
	  if (!root || maxVal <= minVal) return;

	  lv_obj_t* arc = getNthArc(root, 0);
	  if (arc) {
		  lv_arc_set_range(arc, minVal, maxVal);
		  lv_obj_set_style_arc_color(arc, lv_color_hex(arcColor), LV_PART_INDICATOR);
		  lv_arc_set_value(arc, val);
	  }

	  setLabelInt(getNthLabel(root, 1), val);
	}

	void B4RHMITiles::GaugeSetSub(ulong tileHandle, B4RString* sub) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 2), sub);
	}

	// Gauge Getter (Arc 0=gag_arc_val)
	Int B4RHMITiles::GaugeGetValue(ulong tileHandle) {
	  lv_obj_t* arc = getNthArc((lv_obj_t*)tileHandle, 0);
	  return arc ? (Int)lv_arc_get_value(arc) : 0;
	}

	// =========================================================================
	// 5. Spinbox (Panels: 0=spb_pnl_bg | Spinbox: 0=spb_box_val | Labels: 0=title, 1=sub)
	// =========================================================================

    void B4RHMITiles::SpinboxStyle(ulong tileHandle, ulong borderColor, ulong btnColor, Int minVal, Int maxVal, Int stepVal) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        styleCard(getNthPanel(root, 0), borderColor);
        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY);

        lv_obj_t* spb = getNthSpinbox(root, 0);
        if (spb) {
            lv_spinbox_set_range(spb, minVal, maxVal);
            lv_spinbox_set_step(spb, stepVal);
            lv_obj_set_style_bg_color(spb, lv_color_hex(HMI_COL_TRACK_BG), LV_PART_MAIN);
            lv_obj_set_style_bg_opa(spb, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_border_color(spb, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
            lv_obj_set_style_border_width(spb, 1, LV_PART_MAIN);
            lv_obj_set_style_text_color(spb, lv_color_hex(HMI_COL_TEXT_PRIMARY), LV_PART_MAIN);
            lv_obj_set_style_text_align(spb, LV_TEXT_ALIGN_CENTER, LV_PART_MAIN);
            lv_obj_set_style_bg_opa(spb, LV_OPA_TRANSP, LV_PART_CURSOR); // Hide blinking digit cursor
            lv_obj_set_style_text_color(spb, lv_color_hex(HMI_COL_TEXT_PRIMARY), LV_PART_CURSOR);
        }

        // Style the '-' (0) and '+' (1) buttons using btnColor
        lv_color_t cBtn = toLvColor(btnColor);
        for (int i = 0; i < 2; i++) {
            lv_obj_t* btn = getNthButton(root, i);
            if (btn) {
                lv_obj_set_style_bg_color(btn, cBtn, LV_PART_MAIN);
                lv_obj_set_style_bg_opa(btn, LV_OPA_COVER, LV_PART_MAIN);
                lv_obj_set_style_border_color(btn, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
                lv_obj_set_style_border_width(btn, 1, LV_PART_MAIN);
                lv_obj_set_style_text_color(btn, lv_color_hex(HMI_COL_TEXT_INVERSE), LV_PART_MAIN);
            }
        }
    }

	void B4RHMITiles::SpinboxSetTitle(ulong tileHandle, B4RString* title) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
	}

	void B4RHMITiles::SpinboxSetSub(ulong tileHandle, B4RString* sub) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), sub);
	}

	void B4RHMITiles::SpinboxSetValue(ulong tileHandle, Int val) {
	  lv_obj_t* spb = getNthSpinbox((lv_obj_t*)tileHandle, 0);
	  if (spb) lv_spinbox_set_value(spb, val);
	}

	Int B4RHMITiles::SpinboxGetValue(ulong tileHandle) {
	  lv_obj_t* spb = getNthSpinbox((lv_obj_t*)tileHandle, 0);
	  return spb ? (Int)lv_spinbox_get_value(spb) : 0;
	}

	Int B4RHMITiles::SpinboxIncrement(ulong tileHandle) {
	  lv_obj_t* spb = getNthSpinbox((lv_obj_t*)tileHandle, 0);
	  if (!spb) return 0;
	  lv_spinbox_increment(spb);
	  return (Int)lv_spinbox_get_value(spb);
	}

	Int B4RHMITiles::SpinboxDecrement(ulong tileHandle) {
	  lv_obj_t* spb = getNthSpinbox((lv_obj_t*)tileHandle, 0);
	  if (!spb) return 0;
	  lv_spinbox_decrement(spb);
	  return (Int)lv_spinbox_get_value(spb);
	}

    Int B4RHMITiles::SpinboxGetMin(ulong tileHandle) {
        lv_obj_t* spb = getNthSpinbox((lv_obj_t*)tileHandle, 0);
        return spb ? (Int)lv_spinbox_get_min_value(spb) : 0;
    }

    Int B4RHMITiles::SpinboxGetMax(ulong tileHandle) {
        lv_obj_t* spb = getNthSpinbox((lv_obj_t*)tileHandle, 0);
        return spb ? (Int)lv_spinbox_get_max_value(spb) : 0;
    }

	// =========================================================================
	// 6. TrendChart (Panels: 0=cht_pnl_bg | Chart: 0=cht_val_trend | Labels: 0=title, 1=sub)
	// =========================================================================
	
    void B4RHMITiles::TrendChartStyle(ulong tileHandle, ulong borderColor, ulong lineColor, Int minVal, Int maxVal) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        styleCard(getNthPanel(root, 0), borderColor);
        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY); // cht_lbl_title
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY); // cht_lbl_sub

        lv_obj_t* chart = getNthChart(root, 0);
        if (chart) {
            lv_obj_update_layout(root);
            lv_obj_set_clickable(chart, false);
            lv_chart_set_type(chart, LV_CHART_TYPE_LINE);
            lv_chart_set_update_mode(chart, LV_CHART_UPDATE_MODE_CIRCULAR);
            lv_chart_set_axis_range(chart, LV_CHART_AXIS_PRIMARY_Y, minVal, maxVal);
            lv_chart_set_div_line_count(chart, 3, 5);

            lv_obj_set_style_bg_color(chart, lv_color_hex(HMI_COL_TRACK_BG), LV_PART_MAIN);
            lv_obj_set_style_bg_opa(chart, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_border_color(chart, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
            lv_obj_set_style_border_width(chart, 1, LV_PART_MAIN);
            lv_obj_set_style_radius(chart, 4, LV_PART_MAIN);
            lv_obj_set_style_line_color(chart, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
            lv_obj_set_style_line_width(chart, 2, LV_PART_ITEMS);
            lv_obj_set_style_line_opa(chart, LV_OPA_COVER, LV_PART_ITEMS);
            lv_obj_set_style_size(chart, 0, 0, LV_PART_INDICATOR);

            // Create or reuse a native LVGL 9 vertical Y-axis scale on the left of chart
            lv_obj_t* scale = (lv_obj_t*)lv_obj_get_user_data(chart);
            if (!scale) {
                int32_t origX = lv_obj_get_x(chart);
                int32_t origY = lv_obj_get_y(chart);
                int32_t origW = lv_obj_get_width(chart);
                int32_t origH = lv_obj_get_height(chart);
                const int32_t scaleW = 32;

                if (origW > scaleW + 40) {
                    lv_obj_set_x(chart, origX + scaleW);
                    lv_obj_set_width(chart, origW - scaleW);
                }

                scale = lv_scale_create(lv_obj_get_parent(chart));
                lv_obj_set_pos(scale, origX, origY);
                lv_obj_set_size(scale, scaleW, origH);
                lv_scale_set_mode(scale, LV_SCALE_MODE_VERTICAL_LEFT);
                lv_scale_set_total_tick_count(scale, 3);
                lv_scale_set_major_tick_every(scale, 1);
                lv_scale_set_label_show(scale, true);
                lv_obj_set_style_length(scale, 4, LV_PART_INDICATOR);
                lv_obj_set_style_line_color(scale, lv_color_hex(HMI_COL_SCALE_LINE), LV_PART_MAIN);
                lv_obj_set_style_line_color(scale, lv_color_hex(HMI_COL_SCALE_LINE), LV_PART_INDICATOR);
                lv_obj_set_style_text_color(scale, lv_color_hex(HMI_COL_TEXT_SECONDARY), LV_PART_MAIN);
                lv_obj_set_style_text_font(scale, &lv_font_montserrat_10, LV_PART_MAIN);
                lv_obj_set_user_data(chart, scale);
            }
            lv_scale_set_range(scale, minVal, maxVal);

            lv_chart_series_t* ser = lv_chart_get_series_next(chart, NULL);
            if (!ser) {
                ser = lv_chart_add_series(chart, toLvColor(lineColor), LV_CHART_AXIS_PRIMARY_Y);
            } else {
                lv_chart_set_series_color(chart, ser, toLvColor(lineColor));
            }
            lv_chart_refresh(chart);
        }
    }

    void B4RHMITiles::TrendChartAddValue(ulong tileHandle, Int val) {
        lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
        if (!chart) return;
        lv_chart_series_t* ser = lv_chart_get_series_next(chart, NULL);
        if (!ser) {
            ser = lv_chart_add_series(chart, lv_color_hex(HMI_COL_INFO), LV_CHART_AXIS_PRIMARY_Y);
        }
        lv_chart_set_next_value(chart, ser, val);
        lv_chart_refresh(chart);
    }

	void B4RHMITiles::TrendChartSetTitle(ulong tileHandle, B4RString* title) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
	}

	void B4RHMITiles::TrendChartSetSub(ulong tileHandle, B4RString* sub) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), sub);
	}

	void B4RHMITiles::TrendChartClear(ulong tileHandle) {
	  lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
	  if (!chart) return;
	  lv_chart_series_t* ser = lv_chart_get_series_next(chart, NULL);
	  if (ser) lv_chart_set_all_value(chart, ser, LV_CHART_POINT_NONE);
	}

	Int B4RHMITiles::TrendChartGetLastValue(ulong tileHandle) {
	  lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
	  if (!chart) return 0;
	  lv_chart_series_t* ser = lv_chart_get_series_next(chart, NULL);
	  if (!ser) return 0;
	  int32_t* yArr = lv_chart_get_y_array(chart, ser);
	  uint32_t cnt = lv_chart_get_point_count(chart);
	  return (yArr && cnt > 0) ? (Int)yArr[cnt - 1] : 0;
	}

    Int B4RHMITiles::TrendChartCount(ulong tileHandle) {
        lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
        return chart ? (Int)lv_chart_get_point_count(chart) : 0;
    }

    void B4RHMITiles::TrendChartSetCount(ulong tileHandle, Int count) {
        lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
        if (chart && count > 1) {
            lv_chart_set_point_count(chart, (uint32_t)count);
            lv_chart_refresh(chart);
        }
    }

	Int B4RHMITiles::TrendChartSampleCount(ulong tileHandle) {
        lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
        if (!chart) return 0;

        lv_chart_series_t* ser = lv_chart_get_series_next(chart, NULL);
        if (!ser) return 0;

        int32_t* yPts = lv_chart_get_series_y_array(chart, ser);
        if (!yPts) return 0;

        uint32_t cap = lv_chart_get_point_count(chart);
        Int actual = 0;
        for (uint32_t i = 0; i < cap; i++) {
            if (yPts[i] != LV_CHART_POINT_NONE) {
                actual++;
            }
        }
        return actual;
    }

    Int B4RHMITiles::TrendChartGetPoints(ulong tileHandle, ArrayInt* outPoints) {
        lv_obj_t* chart = getNthChart((lv_obj_t*)tileHandle, 0);
        if (!chart || !outPoints || !outPoints->data) return 0;

        lv_chart_series_t* ser = lv_chart_get_series_next(chart, NULL);
        if (!ser) return 0;

        int32_t* yArr = lv_chart_get_y_array(chart, ser);
        if (!yArr) return 0;

        uint32_t cnt = lv_chart_get_point_count(chart);
        uint32_t copyCnt = (cnt < (uint32_t)outPoints->length) ? cnt : (uint32_t)outPoints->length;

        Int* dst = (Int*)outPoints->data;
        for (uint32_t i = 0; i < copyCnt; i++) {
            dst[i] = (yArr[i] == LV_CHART_POINT_NONE) ? 0 : (Int)yArr[i];
        }
        return (Int)copyCnt;
    }

	// =========================================================================
	// 7. SwitchCard (Panels: 0=swi_pnl_bg | Switch: 0=swi_btn_toggle | Labels: 0=title, 1=sub)
	// =========================================================================

	void B4RHMITiles::SwitchCardStyle(ulong tileHandle, ulong borderColor, ulong onColor, ulong offColor) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_obj_set_user_data(root, (void*)(uintptr_t)offColor);

        styleCard(getNthPanel(root, 0), borderColor);
        styleCardTitleSub(root);

        lv_obj_t* sw = getNthSwitch(root, 0);
        if (sw) {
            lv_obj_set_user_data(sw, (void*)(uintptr_t)onColor);

            // Strip focus outlines & shadows
            lv_obj_set_style_outline_width(sw, 0, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_outline_width(sw, 0, LV_PART_MAIN | LV_STATE_FOCUSED);
            lv_obj_set_style_outline_width(sw, 0, LV_PART_MAIN | LV_STATE_PRESSED);
            lv_obj_set_style_shadow_width(sw, 0, LV_PART_MAIN | LV_STATE_DEFAULT);

            // OFF track (default state) — 1px light-gray border
            lv_obj_set_style_bg_color(sw, toLvColor(offColor), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_bg_opa(sw, LV_OPA_COVER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_border_color(sw, lv_color_hex(0xCBD5E1), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_border_width(sw, 2, LV_PART_MAIN | LV_STATE_DEFAULT);

            // ON track (checked state) — match MAIN bg to onColor so zero dark pixels bleed around corners!
            lv_obj_set_style_bg_color(sw, toLvColor(onColor), LV_PART_MAIN | LV_STATE_CHECKED);
            lv_obj_set_style_bg_opa(sw, LV_OPA_COVER, LV_PART_MAIN | LV_STATE_CHECKED);
            lv_obj_set_style_border_color(sw, lv_color_hex(0xCBD5E1), LV_PART_MAIN | LV_STATE_CHECKED);
            lv_obj_set_style_border_width(sw, 2, LV_PART_MAIN | LV_STATE_CHECKED);

            lv_obj_set_style_bg_color(sw, toLvColor(onColor), LV_PART_INDICATOR | LV_STATE_CHECKED);
            lv_obj_set_style_bg_opa(sw, LV_OPA_COVER, LV_PART_INDICATOR | LV_STATE_CHECKED);
            lv_obj_set_style_border_width(sw, 0, LV_PART_INDICATOR | LV_STATE_CHECKED);

            // Clean white thumb knob
            lv_obj_set_style_bg_color(sw, lv_color_hex(0xFFFFFF), LV_PART_KNOB);
            lv_obj_set_style_bg_opa(sw, LV_OPA_COVER, LV_PART_KNOB);
            lv_obj_set_style_pad_all(sw, -3, LV_PART_KNOB);
        }

    }

	void B4RHMITiles::SwitchCardSetTitle(ulong tileHandle, B4RString* title) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
	}

	void B4RHMITiles::SwitchCardSetSub(ulong tileHandle, B4RString* sub) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), sub);
	}

	void B4RHMITiles::SwitchCardSetState(ULong root, bool checked) {
		lv_obj_t* obj = (lv_obj_t*)(uintptr_t)root;
		if (!obj) return;

		lv_obj_t* pnl     = getNthPanel(obj, 0);
		lv_obj_t* sw      = getNthSwitch(obj, 0);
		lv_obj_t* lbl_sub = getNthLabel(obj, 2); // 0=icon, 1=title, 2=sub (verify index if no icon)

		if (sw) {
			if (checked) lv_obj_add_state(sw, LV_STATE_CHECKED);
			else         lv_obj_clear_state(sw, LV_STATE_CHECKED);
		}

		// Update sub-label color & text to reflect ON vs OFF cleanly
		uint32_t stateColor = checked ? COLOR_OK : COLOR_ALARM; // green when ON, red when OFF
		if (lbl_sub) {
			lv_obj_set_style_text_color(lbl_sub, lv_color_hex(stateColor), LV_PART_MAIN);
		}
		if (pnl) {
			lv_obj_set_style_border_color(pnl, lv_color_hex(checked ? COLOR_OK : COLOR_BORDER), LV_PART_MAIN);
		}
	}

	bool B4RHMITiles::SwitchCardGetState(ulong tileHandle) {
	  lv_obj_t* sw = getNthSwitch((lv_obj_t*)tileHandle, 0);
	  return sw ? lv_obj_has_state(sw, LV_STATE_CHECKED) : false;
	}

	// =========================================================================
	// 8. ListBox (Panels: 0=lst_pnl_bg | Roller: 0=lst_btn_select | Labels: 0=title, 1=sub)
	// =========================================================================

	void B4RHMITiles::ListBoxStyle(ulong tileHandle, ulong borderColor, ulong selectColor) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        styleCard(getNthPanel(root, 0), borderColor);
        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY);

        lv_obj_t* roller = getNthRoller(root, 0);
        if (roller) {
            lv_obj_set_clickable(roller, true);
            lv_obj_set_scroll_chain(roller, false);
            lv_roller_set_visible_row_count(roller, 3);

            // Dark slate background for unselected roller rows
            lv_obj_set_style_bg_color(roller, lv_color_hex(HMI_COL_TRACK_BG), LV_PART_MAIN);
            lv_obj_set_style_bg_grad_dir(roller, LV_GRAD_DIR_NONE, LV_PART_MAIN);
            lv_obj_set_style_bg_opa(roller, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_border_color(roller, lv_color_hex(HMI_COL_TRACK_BORDER), LV_PART_MAIN);
            lv_obj_set_style_border_width(roller, 1, LV_PART_MAIN);
            lv_obj_set_style_radius(roller, 6, LV_PART_MAIN);
            lv_obj_set_style_text_color(roller, lv_color_hex(HMI_COL_TEXT_SECONDARY), LV_PART_MAIN);

            // Force solid selectColor on LV_PART_SELECTED (disable any theme gradient)
            lv_color_t cSel = toLvColor(selectColor);
            lv_obj_set_style_bg_grad_dir(roller, LV_GRAD_DIR_NONE, LV_PART_SELECTED);
            lv_obj_set_style_bg_color(roller, cSel, LV_PART_SELECTED);
            lv_obj_set_style_bg_grad_color(roller, cSel, LV_PART_SELECTED);
            lv_obj_set_style_bg_opa(roller, LV_OPA_COVER, LV_PART_SELECTED);
            lv_obj_set_style_text_color(roller, lv_color_hex(HMI_COL_TEXT_PRIMARY), LV_PART_SELECTED);
            lv_obj_invalidate(roller);
        }
    }

	void B4RHMITiles::ListBoxSetTitle(ulong tileHandle, B4RString* title) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
	}

	void B4RHMITiles::ListBoxSetSub(ulong tileHandle, B4RString* sub) {
	  setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), sub);
	}

    void B4RHMITiles::ListBoxSetItems(ulong tileHandle, ArrayObject* items) {
        lv_obj_t* roller = getNthRoller((lv_obj_t*)tileHandle, 0);
        if (!roller || !items || !items->data || items->length == 0) return;

        char buf[320];
        uint16_t pos = 0;
        B4RString** strs = (B4RString**)items->data;

        for (uint16_t i = 0; i < items->length; i++) {
            if (i > 0 && pos < sizeof(buf) - 1) {
                buf[pos++] = '\n';
            }
            if (strs[i] && strs[i]->data) {
                const char* s = strs[i]->data;
                while (*s && pos < sizeof(buf) - 1) {
                    buf[pos++] = *s++;
                }
            }
        }
        buf[pos] = '\0';
        lv_roller_set_options(roller, buf, LV_ROLLER_MODE_NORMAL);
    }


	void B4RHMITiles::ListBoxSetSelectedIndex(ulong tileHandle, Int index) {
	  lv_obj_t* roller = getNthRoller((lv_obj_t*)tileHandle, 0);
	  if (roller && index >= 0) {
		  lv_roller_set_selected(roller, (uint32_t)index, LV_ANIM_OFF);
	  }
	}

	Int B4RHMITiles::ListBoxGetSelectedIndex(ulong tileHandle) {
	  lv_obj_t* roller = getNthRoller((lv_obj_t*)tileHandle, 0);
	  return roller ? (Int)lv_roller_get_selected(roller) : 0;
	}

	B4RString* B4RHMITiles::ListBoxGetSelectedText(ulong tileHandle) {
		lv_obj_t* roller = getNthRoller((lv_obj_t*)tileHandle, 0);
		char buf[64] = "";
		if (roller) {
			lv_roller_get_selected_str(roller, buf, sizeof(buf));
		}
		size_t len = strlen(buf);
		char* strBuf = (char*)(StackMemory::buffer + StackMemory::cp);
		StackMemory::cp += len + 1;
		memcpy(strBuf, buf, len + 1);
		B4RString* str = CreateStackMemoryObject(B4RString);
		str->data = strBuf;
		return str;
	}

	void B4RHMITiles::ListBoxClear(ulong tileHandle) {
	  lv_obj_t* roller = getNthRoller((lv_obj_t*)tileHandle, 0);
	  if (roller) {
		  lv_roller_set_options(roller, "", LV_ROLLER_MODE_NORMAL);
	  }
	}

	// =========================================================================
    // 9. AlarmBanner (Panel: 0=alm_pnl_bg | Labels: 0=title, 1=state, 2=sub)
    // =========================================================================
    
	void B4RHMITiles::AlarmBannerStyle(ulong tileHandle, ulong borderColor) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_obj_t* pnlBg = getNthPanel(root, 0);
        if (pnlBg) {
            lv_obj_set_style_bg_grad_dir(pnlBg, LV_GRAD_DIR_NONE, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_bg_color(pnlBg, lv_color_hex(HMI_COL_CARD_BG_TOP), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_bg_opa(pnlBg, LV_OPA_COVER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_border_color(pnlBg, toLvColor(borderColor), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_border_width(pnlBg, HMI_CARD_BORDER_WIDTH, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_radius(pnlBg, HMI_CARD_RADIUS, LV_PART_MAIN | LV_STATE_DEFAULT);
        }

        setLabelHex(getNthLabel(root, 0), HMI_COL_TEXT_SECONDARY);
        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_CALM);
        setLabelHex(getNthLabel(root, 2), HMI_COL_TEXT_SECONDARY);
        lv_obj_set_user_data(root, (void*)0);
    }

    void B4RHMITiles::AlarmBannerSetTitle(ulong tileHandle, B4RString* title) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
    }

    void B4RHMITiles::AlarmBannerSetSub(ulong tileHandle, B4RString* sub) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 2), sub);
    }

    void B4RHMITiles::AlarmBannerSetState(ulong tileHandle, Int level, B4RString* stateText, ulong stateColor) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_color_t col = toLvColor(stateColor);
        lv_obj_t* pnlBg    = getNthPanel(root, 0);
        lv_obj_t* lblTitle = getNthLabel(root, 0);
        lv_obj_t* lblState = getNthLabel(root, 1);
        lv_obj_t* lblSub   = getNthLabel(root, 2);

        if (level <= 0) {
            // Normal State: calm low-contrast card gradient (no bright green distraction)
            if (pnlBg) {
                lv_obj_set_style_bg_color(pnlBg, lv_color_hex(HMI_COL_CARD_BG_TOP), LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_bg_grad_color(pnlBg, lv_color_hex(HMI_COL_CARD_BG_BOT), LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_border_color(pnlBg, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN | LV_STATE_DEFAULT);
            }
            if (lblTitle) lv_obj_set_style_text_color(lblTitle, lv_color_hex(HMI_COL_TEXT_SECONDARY), LV_PART_MAIN | LV_STATE_DEFAULT);
            if (lblState) lv_obj_set_style_text_color(lblState, lv_color_hex(HMI_COL_TEXT_CALM), LV_PART_MAIN | LV_STATE_DEFAULT);
            if (lblSub)   lv_obj_set_style_text_color(lblSub,   lv_color_hex(HMI_COL_TEXT_SECONDARY), LV_PART_MAIN | LV_STATE_DEFAULT);
        } else {
            // Abnormal State (WARN / ALARM): solid alert fill with crisp white text
            lv_color_t txtCol = lv_color_hex(HMI_COL_TEXT_INVERSE);
            if (pnlBg) {
                lv_obj_set_style_bg_color(pnlBg, col, LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_bg_grad_color(pnlBg, col, LV_PART_MAIN | LV_STATE_DEFAULT);
                lv_obj_set_style_border_color(pnlBg, txtCol, LV_PART_MAIN | LV_STATE_DEFAULT);
            }
            if (lblTitle) lv_obj_set_style_text_color(lblTitle, txtCol, LV_PART_MAIN | LV_STATE_DEFAULT);
            if (lblState) lv_obj_set_style_text_color(lblState, txtCol, LV_PART_MAIN | LV_STATE_DEFAULT);
            if (lblSub)   lv_obj_set_style_text_color(lblSub,   txtCol, LV_PART_MAIN | LV_STATE_DEFAULT);
        }

        if (lblState) setLabelStr(lblState, stateText);
        lv_obj_invalidate(root);
    }

    Int B4RHMITiles::AlarmBannerGetState(ulong tileHandle) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        return root ? (Int)(intptr_t)lv_obj_get_user_data(root) : 0;
    }

	// =========================================================================
    // 10. SliderCard (Panel: 0=sld_pnl_bg | Slider: 0=sld_btn_val | Labels: 0=title, 1=value, 2=sub)
    // =========================================================================

    void B4RHMITiles::SliderCardStyle(ulong tileHandle, ulong borderColor, ulong fillColor, Int minVal, Int maxVal) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_color_t cFill = toLvColor(fillColor);
        styleCard(getNthPanel(root, 0), borderColor);
        styleCardTitleValueSub(root);

        lv_obj_t* sld = getNthSlider(root, 0);
        if (sld) {
            lv_obj_set_clickable(sld, true);
            lv_obj_set_scroll_chain(sld, false);
            lv_slider_set_range(sld, minVal, maxVal);

            // Unfilled track (square industrial corners matching HMI_BAR_RADIUS)
            lv_obj_set_style_bg_color(sld, lv_color_hex(HMI_COL_TRACK_BG), LV_PART_MAIN);
            lv_obj_set_style_bg_opa(sld, LV_OPA_COVER, LV_PART_MAIN);
            lv_obj_set_style_border_color(sld, lv_color_hex(HMI_COL_CARD_BORDER), LV_PART_MAIN);
            lv_obj_set_style_border_width(sld, 1, LV_PART_MAIN);
            lv_obj_set_style_radius(sld, HMI_BAR_RADIUS, LV_PART_MAIN);

            // Filled indicator
            lv_obj_set_style_bg_color(sld, cFill, LV_PART_INDICATOR);
            lv_obj_set_style_bg_opa(sld, LV_OPA_COVER, LV_PART_INDICATOR);
            lv_obj_set_style_radius(sld, HMI_BAR_RADIUS, LV_PART_INDICATOR);

            // Clean knob matching fill color with crisp white ring
            lv_obj_set_style_bg_color(sld, cFill, LV_PART_KNOB);
            lv_obj_set_style_bg_opa(sld, LV_OPA_COVER, LV_PART_KNOB);
            lv_obj_set_style_border_color(sld, lv_color_hex(HMI_COL_CARD_BG_TOP), LV_PART_KNOB);
            lv_obj_set_style_border_width(sld, 2, LV_PART_KNOB);
            lv_obj_set_style_pad_all(sld, 4, LV_PART_KNOB);

            lv_obj_update_layout(root);

            lv_obj_t* scale = (lv_obj_t*)lv_obj_get_user_data(sld);
            if (!scale) {
                int32_t origX = lv_obj_get_x(sld);
                int32_t origY = lv_obj_get_y(sld);
                int32_t origW = lv_obj_get_width(sld);
                int32_t origH = lv_obj_get_height(sld);

                lv_obj_set_y(sld, origY - 8);

                scale = lv_scale_create(lv_obj_get_parent(sld));
                lv_obj_set_pos(scale, origX, origY + origH - 2);
                lv_obj_set_size(scale, origW, 20);
                lv_scale_set_mode(scale, LV_SCALE_MODE_HORIZONTAL_BOTTOM);
                lv_scale_set_total_tick_count(scale, 5);
                lv_scale_set_major_tick_every(scale, 2);
                lv_scale_set_label_show(scale, true);
                lv_obj_set_style_length(scale, 4, LV_PART_INDICATOR);
                lv_obj_set_style_line_color(scale, lv_color_hex(HMI_COL_SCALE_LINE), LV_PART_MAIN);
                lv_obj_set_style_line_color(scale, lv_color_hex(HMI_COL_SCALE_LINE), LV_PART_INDICATOR);
                lv_obj_set_style_text_color(scale, lv_color_hex(HMI_COL_TEXT_SECONDARY), LV_PART_MAIN);
                lv_obj_set_style_text_font(scale, &lv_font_montserrat_10, LV_PART_MAIN);
                lv_obj_set_user_data(sld, scale);
            }
            lv_scale_set_range(scale, minVal, maxVal);
        }
    }

    void B4RHMITiles::SliderCardSetTitle(ulong tileHandle, B4RString* title) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
    }

    void B4RHMITiles::SliderCardSetSub(ulong tileHandle, B4RString* sub) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 2), sub);
    }

    void B4RHMITiles::SliderCardSetValue(ulong tileHandle, Int val) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_obj_t* sld = getNthSlider(root, 0);
        if (sld) {
			lv_slider_set_value(sld, val, LV_ANIM_OFF);
			setLabelInt(getNthLabel(root, 1), val);
		}
    }

    Int B4RHMITiles::SliderCardGetValue(ulong tileHandle) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return 0;

        lv_obj_t* sld = getNthSlider(root, 0);
        Int val = sld ? (Int)lv_slider_get_value(sld) : 0;
        // Keep the center readout label synchronized automatically when read
        setLabelInt(getNthLabel(root, 1), val);
        return val;
    }

	// =========================================================================
	// 11. INDICATOR CARD (ind)
	// =========================================================================

    void B4RHMITiles::IndicatorCardStyle(ulong tileHandle, ulong borderColor, ulong ledOnColor, Byte symIcon) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_obj_add_flag(root, LV_OBJ_FLAG_CLICKABLE);

        lv_obj_t* pnl = getNthPanel(root, 0);
        styleCard(pnl, borderColor);
        if (pnl) {
            lv_obj_add_flag(pnl, LV_OBJ_FLAG_CLICKABLE);
            lv_obj_add_flag(pnl, LV_OBJ_FLAG_EVENT_BUBBLE);
        }

        // Store ledOnColor on the LED's user_data so IndicatorCardSetState can reuse it anytime
        lv_obj_t* led = getNthLed(root, 0);
        if (led) {
            lv_obj_set_user_data(led, (void*)(uintptr_t)ledOnColor);
            lv_led_set_color(led, toLvColor(ledOnColor));
            lv_obj_set_style_radius(led, LV_RADIUS_CIRCLE, LV_PART_MAIN);
            lv_obj_set_style_border_width(led, 2, LV_PART_MAIN);
        }

        lv_obj_t* lblIcon = getNthLabel(root, 0);
        if (lblIcon) {
            if (symIcon <= 0x38) {
                lv_obj_remove_flag(lblIcon, LV_OBJ_FLAG_HIDDEN);
                lv_label_set_text(lblIcon, mapLVGLSymbol(symIcon));
                lv_obj_set_style_text_color(lblIcon, toLvColor(borderColor), LV_PART_MAIN);
            } else {
                lv_obj_add_flag(lblIcon, LV_OBJ_FLAG_HIDDEN);
            }
        }

        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY); // Title
        setLabelHex(getNthLabel(root, 2), HMI_COL_TEXT_PRIMARY);   // Sub

        // Default to clean OFF appearance until IndicatorCardSetState is called
        IndicatorCardSetState(tileHandle, false, nullptr);
    }

	void B4RHMITiles::IndicatorCardSetTitle(ulong tileHandle, B4RString* title) {
		lv_obj_t* root = (lv_obj_t*)tileHandle;
		if (!root) return;
		lv_obj_t* lbl = getNthLabel(root, 1);
		if (lbl && title) lv_label_set_text(lbl, title->data);
	}

	void B4RHMITiles::IndicatorCardSetSub(ulong tileHandle, B4RString* subText) {
		lv_obj_t* root = (lv_obj_t*)tileHandle;
		if (!root) return;
		lv_obj_t* lbl = getNthLabel(root, 2);
		if (lbl && subText) lv_label_set_text(lbl, subText->data);
	}

    void B4RHMITiles::IndicatorCardSetState(ulong tileHandle, bool isOn, B4RString* subText) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_obj_t* led = getNthLed(root, 0);
        if (led) {
            uint32_t onCol = (uint32_t)(uintptr_t)lv_obj_get_user_data(led);
            if (onCol == 0) onCol = COLOR_OK;

            // Strict flat matte indicator, no drop shadows or glow halos
            lv_obj_set_style_shadow_width(led, 0, LV_PART_MAIN);
            lv_obj_set_style_shadow_opa(led, LV_OPA_TRANSP, LV_PART_MAIN);
            lv_led_on(led); // Keep full brightness so slate gray doesn't crush to black

            if (isOn) {
                lv_obj_add_state(led, LV_STATE_CHECKED);
                lv_led_set_color(led, toLvColor(onCol));
                lv_obj_set_style_border_color(led, toLvColor(COLOR_WHITE), LV_PART_MAIN);
            } else {
                lv_obj_remove_state(led, LV_STATE_CHECKED);
                lv_led_set_color(led, toLvColor(COLOR_BORDER));
                lv_obj_set_style_border_color(led, toLvColor(COLOR_BORDER), LV_PART_MAIN);
            }
        }

        if (subText) {
            lv_obj_t* lblSub = getNthLabel(root, 2);
            if (lblSub) lv_label_set_text(lblSub, subText->data);
        }
    }

    bool B4RHMITiles::IndicatorCardGetState(ulong tileHandle) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return false;
        lv_obj_t* led = getNthLed(root, 0);
        if (!led) return false;
        return lv_obj_has_state(led, LV_STATE_CHECKED);
    }

	// =========================================================================
	// 12. MultiReadout (mro) — 120x120 3x2 String Grid
	// =========================================================================

    // MultiReadout Style
    void B4RHMITiles::MultiReadoutStyle(ulong tileHandle, ulong borderColor, Byte symIcon) {
        lv_obj_t* root = (lv_obj_t*)tileHandle;
        if (!root) return;

        lv_obj_add_flag(root, LV_OBJ_FLAG_CLICKABLE);

        // Get panel and set clickable option
        lv_obj_t* pnl = getNthPanel(root, 0);
        if (pnl) {
            styleCard(pnl, borderColor);
            lv_obj_add_flag(pnl, LV_OBJ_FLAG_CLICKABLE);
            lv_obj_add_flag(pnl, LV_OBJ_FLAG_EVENT_BUBBLE);
        }

        lv_obj_t* lblIcon = getNthLabel(root, 0);
        if (lblIcon) {
            if (symIcon <= 0x38) {
                lv_obj_remove_flag(lblIcon, LV_OBJ_FLAG_HIDDEN);
                lv_label_set_text(lblIcon, mapLVGLSymbol(symIcon));
                lv_obj_set_style_text_color(lblIcon, toLvColor(borderColor), LV_PART_MAIN);
            } else {
                lv_obj_add_flag(lblIcon, LV_OBJ_FLAG_HIDDEN);
            }
        }

        setLabelHex(getNthLabel(root, 1), HMI_COL_TEXT_SECONDARY); // Title
		
        for (uint8_t i = 2; i <= 7; i++) {
            setLabelHex(getNthLabel(root, i), HMI_COL_TEXT_PRIMARY); // Cells C1..C6
        }
        
		setLabelHex(getNthLabel(root, 8), HMI_COL_TEXT_SECONDARY); // Sub
    }

    // MultiReadout Setters
    void B4RHMITiles::MultiReadoutSetTitle(ulong tileHandle, B4RString* title) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), title);
    }

    void B4RHMITiles::MultiReadoutSetSub(ulong tileHandle, B4RString* sub) {
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 8), sub);
    }

    void B4RHMITiles::MultiReadoutSetCell(ulong tileHandle, Byte cellIndex, B4RString* text) {
        if (cellIndex < 1 || cellIndex > 6) return;
        setLabelStr(getNthLabel((lv_obj_t*)tileHandle, cellIndex + 1), text); // cellIndex 1..6 -> Label 2..7
    }

    void B4RHMITiles::MultiReadoutSetCellColor(ulong tileHandle, Byte cellIndex, ulong color) {
        if (cellIndex < 1 || cellIndex > 6) return;
        setLabelHex(getNthLabel((lv_obj_t*)tileHandle, cellIndex + 1), color);
    }

    void B4RHMITiles::MultiReadoutSetAllCells(ulong tileHandle, B4RString* c1, B4RString* c2, B4RString* c3, B4RString* c4, B4RString* c5, B4RString* c6) {
        MultiReadoutSetCell(tileHandle, 1, c1);
        MultiReadoutSetCell(tileHandle, 2, c2);
        MultiReadoutSetCell(tileHandle, 3, c3);
        MultiReadoutSetCell(tileHandle, 4, c4);
        MultiReadoutSetCell(tileHandle, 5, c5);
        MultiReadoutSetCell(tileHandle, 6, c6);
    }

    // MultiReadout Getters

    B4RString* B4RHMITiles::MultiReadoutGetTitle(ulong tileHandle) {
        return getLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1));
    }

    B4RString* B4RHMITiles::MultiReadoutGetSub(ulong tileHandle) {
        return getLabelStr(getNthLabel((lv_obj_t*)tileHandle, 8));
    }

    B4RString* B4RHMITiles::MultiReadoutGetCell(ulong tileHandle, Byte cellIndex) {
        if (cellIndex < 1 || cellIndex > 6) return getLabelStr(nullptr);
        return getLabelStr(getNthLabel((lv_obj_t*)tileHandle, cellIndex + 1));
    }

	// =========================================================================
	// 13. NEW
	// =========================================================================

	// =========================================================================
} // END CLASS
