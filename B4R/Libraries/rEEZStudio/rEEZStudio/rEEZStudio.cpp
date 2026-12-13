//==============================================
// Library:     rEEZStudio
// Brief:       B4R Wrapper & LVGL 9 Bridge for EEZ Studio C/C++ Bindings
// Description: Initializes LVGL 9, connects display and touch callbacks to rLovyanGFXEx, runs EEZ Studio ui_init()/ui_tick(), and provides generic widget & event helpers.
// Author:      Robert W.B. Linn (c) 2026 MIT — see LICENSE file.
// Date:        20261129
// DependsOn:   lvgl (v9.x), rLovyanGFXEx, EEZ Studio generated files (ui.h, screens.c, etc.)
// Hardware:    ESP32-CYD-SUNTON, B4R 4.10 (64 bit), IDE ESP32 Dev Module, Arduino Board Manager ESP32 3.3.12.
//==============================================

#include "B4RDefines.h"
#include "rEEZStudio.h"

static uint8_t* draw_buf = nullptr;
static int32_t touch_x = 0;
static int32_t touch_y = 0;
static uint32_t last_touch_ms = 0;

static B4R::B4RLOVYANGFXEX* s_lcd = nullptr;

static void my_disp_flush(lv_display_t *disp, const lv_area_t *area, uint8_t *px_map) {
	if (!s_lcd) {
		lv_display_flush_ready(disp);
		return;
	}

	uint32_t w = (area->x2 - area->x1 + 1);
	uint32_t h = (area->y2 - area->y1 + 1);

	B4R::Array arr;
	arr.data = px_map;
	arr.length = w * h;

	s_lcd->PushImage(area->x1, area->y1, w, h, &arr);

	lv_display_flush_ready(disp);
}

static void my_touch_read(lv_indev_t *indev, lv_indev_data_t *data) {
	if (last_touch_ms > 0 && (millis() - last_touch_ms) < 200) {
		data->state = LV_INDEV_STATE_PRESSED;
		data->point.x = touch_x;
		data->point.y = touch_y;
	} else {
		data->state = LV_INDEV_STATE_RELEASED;
	}
}

namespace B4R
{
	SubVoidInt B4REEZStudio::ClickSub = nullptr;
	SubVoidIntInt B4REEZStudio::ValueChangedSub = nullptr;

	void B4REEZStudio::OnObjClicked(lv_event_t * e) {
		if (ClickSub != nullptr) {
			Int tag = (Int)(intptr_t)lv_event_get_user_data(e);
			ClickSub(tag);
		}
	}

	void B4REEZStudio::OnObjValueChanged(lv_event_t * e) {
		if (ValueChangedSub != nullptr) {
			lv_obj_t * target = (lv_obj_t*)lv_event_get_target(e);
			Int tag = (Int)(intptr_t)lv_event_get_user_data(e);
			Int val = 0;

			if (lv_obj_check_type(target, &lv_slider_class)) {
				val = (Int)lv_slider_get_value(target);
			} else if (lv_obj_check_type(target, &lv_arc_class)) {
				val = (Int)lv_arc_get_value(target);
			} else if (lv_obj_check_type(target, &lv_dropdown_class)) {
				val = (Int)lv_dropdown_get_selected(target);
			} else if (lv_obj_check_type(target, &lv_roller_class)) {
				val = (Int)lv_roller_get_selected(target);
			} else if (lv_obj_check_type(target, &lv_spinbox_class)) {
				val = (Int)lv_spinbox_get_value(target);
			} else {
				val = lv_obj_has_state(target, LV_STATE_CHECKED) ? 1 : 0;
			}

			ValueChangedSub(tag, val);
		}
	}

	void B4REEZStudio::Initialize(Object* Lcd, SubVoidInt ClickSub, Int Width, Int Height) {

		s_lcd = Lcd ? (B4R::B4RLOVYANGFXEX*)Lcd->data.PointerField : nullptr;
		
		this->ClickSub = ClickSub;

		lv_init();
		lv_tick_set_cb(millis);

		size_t buf_size = (size_t)Width * 20 * 2;
		draw_buf = (uint8_t*)malloc(buf_size);

		lv_display_t *disp = lv_display_create(Width, Height);
		lv_display_set_flush_cb(disp, my_disp_flush);
		lv_display_set_buffers(disp, draw_buf, NULL, buf_size, LV_DISPLAY_RENDER_MODE_PARTIAL);

		lv_indev_t *indev = lv_indev_create();
		lv_indev_set_type(indev, LV_INDEV_TYPE_POINTER);
		lv_indev_set_read_cb(indev, my_touch_read);

		ui_init();
	}

	void B4REEZStudio::Tick() {
		lv_timer_handler();
		ui_tick();
	}

	void B4REEZStudio::SetTouch(ULong X, ULong Y) {
		touch_x = (int32_t)X;
		touch_y = (int32_t)Y;
		last_touch_ms = millis();
	}

	void B4REEZStudio::RegisterClick(ULong Obj, Int Tag) {
		if (Obj == 0) return;
		lv_obj_add_event_cb((lv_obj_t*)Obj, OnObjClicked, LV_EVENT_CLICKED, (void*)(intptr_t)Tag);
	}

	void B4REEZStudio::RegisterValueChanged(SubVoidIntInt ValueChangedSub, ULong Obj, Int Tag) {
		if (Obj == 0) return;
		this->ValueChangedSub = ValueChangedSub;
		lv_obj_add_event_cb((lv_obj_t*)Obj, OnObjValueChanged, LV_EVENT_VALUE_CHANGED, (void*)(intptr_t)Tag);
	}

	void B4REEZStudio::SetLabelText(ULong Obj, ArrayByte* Text) {
		if (Obj == 0 || Text == nullptr) return;
		char* buf = (char*)malloc(Text->length + 1);
		if (buf == nullptr) return;
		memcpy(buf, Text->data, Text->length);
		buf[Text->length] = '\0';
		lv_label_set_text((lv_obj_t*)Obj, buf);
		free(buf);
	}

	void B4REEZStudio::SetLabelColor(ULong Obj, ULong Color) {
		if (Obj == 0) return;
		lv_obj_set_style_text_color((lv_obj_t*)Obj, lv_color_hex((uint32_t)Color), LV_PART_MAIN);
	}

	void B4REEZStudio::SetPos(ULong Obj, int X, int Y) {
		if (Obj == 0) return;
		lv_obj_set_pos((lv_obj_t*)Obj, X, Y);
	}

	void B4REEZStudio::SetVisible(ULong Obj, bool Visible) {
		if (Obj == 0) return;
		if (Visible) {
			lv_obj_clear_flag((lv_obj_t*)Obj, LV_OBJ_FLAG_HIDDEN);
		} else {
			lv_obj_add_flag((lv_obj_t*)Obj, LV_OBJ_FLAG_HIDDEN);
		}
	}

	void B4REEZStudio::SetSliderValue(ULong Obj, Int Value, bool Animated) {
		if (Obj == 0) return;
		lv_slider_set_value((lv_obj_t*)Obj, (int32_t)Value, Animated ? LV_ANIM_ON : LV_ANIM_OFF);
	}

	Int B4REEZStudio::GetSliderValue(ULong Obj) {
		if (Obj == 0) return 0;
		return (Int)lv_slider_get_value((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SetCheckable(ULong Obj, bool Checkable) {
		if (Obj == 0) return;
		if (Checkable) {
			lv_obj_add_flag((lv_obj_t*)Obj, LV_OBJ_FLAG_CHECKABLE);
		} else {
			lv_obj_clear_flag((lv_obj_t*)Obj, LV_OBJ_FLAG_CHECKABLE);
		}
	}

	void B4REEZStudio::SetChecked(ULong Obj, bool Checked) {
		if (Obj == 0) return;
		if (Checked) {
			lv_obj_add_state((lv_obj_t*)Obj, LV_STATE_CHECKED);
		} else {
			lv_obj_remove_state((lv_obj_t*)Obj, LV_STATE_CHECKED);
		}
	}

	bool B4REEZStudio::GetChecked(ULong Obj) {
		if (Obj == 0) return false;
		return lv_obj_has_state((lv_obj_t*)Obj, LV_STATE_CHECKED);
	}

	void B4REEZStudio::LoadScreen(Int ScreenIndex) {
		loadScreen((enum ScreensEnum)ScreenIndex);
	}

	void B4REEZStudio::SetArcValue(ULong Obj, Int Value) {
		if (Obj == 0) return;
		lv_arc_set_value((lv_obj_t*)Obj, (int32_t)Value);
	}

	Int B4REEZStudio::GetArcValue(ULong Obj) {
		if (Obj == 0) return 0;
		return (Int)lv_arc_get_value((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SetBarValue(ULong Obj, Int Value, bool Animated) {
		if (Obj == 0) return;
		lv_bar_set_value((lv_obj_t*)Obj, (int32_t)Value, Animated ? LV_ANIM_ON : LV_ANIM_OFF);
	}

	void B4REEZStudio::SetScaleNeedleValue(ULong ScaleObj, ULong NeedleLineObj, Int NeedleLength, Int Value) {
		if (ScaleObj == 0 || NeedleLineObj == 0) return;
		lv_scale_set_line_needle_value((lv_obj_t*)ScaleObj, (lv_obj_t*)NeedleLineObj, (int32_t)NeedleLength, (int32_t)Value);
	}

	void B4REEZStudio::SetDropdownOptions(ULong Obj, ArrayByte* Options) {
		if (Obj == 0 || Options == nullptr) return;
		char* buf = (char*)malloc(Options->length + 1);
		if (buf == nullptr) return;
		memcpy(buf, Options->data, Options->length);
		buf[Options->length] = '\0';
		lv_dropdown_set_options((lv_obj_t*)Obj, buf);
		free(buf);
	}
		
	void B4REEZStudio::SetDropdownSelected(ULong Obj, UInt Index) {
		if (Obj == 0) return;
		lv_dropdown_set_selected((lv_obj_t*)Obj, (uint32_t)Index);
	}

	UInt B4REEZStudio::GetDropdownSelected(ULong Obj) {
		if (Obj == 0) return 0;
		return (UInt)lv_dropdown_get_selected((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SetRollerOptions(ULong Obj, ArrayByte* Options, bool Infinite) {
		if (Obj == 0 || Options == nullptr) return;
		char* buf = (char*)malloc(Options->length + 1);
		if (buf == nullptr) return;
		memcpy(buf, Options->data, Options->length);
		buf[Options->length] = '\0';
		lv_roller_set_options((lv_obj_t*)Obj, buf, Infinite ? LV_ROLLER_MODE_INFINITE : LV_ROLLER_MODE_NORMAL);
		free(buf);
	}

	void B4REEZStudio::SetRollerSelected(ULong Obj, UInt Index, bool Animated) {
		if (Obj == 0) return;
		lv_roller_set_selected((lv_obj_t*)Obj, (uint32_t)Index, Animated ? LV_ANIM_ON : LV_ANIM_OFF);
	}

	UInt B4REEZStudio::GetRollerSelected(ULong Obj) {
		if (Obj == 0) return 0;
		return (UInt)lv_roller_get_selected((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SetLedOn(ULong Obj, bool On) {
		if (Obj == 0) return;
		if (On) {
			lv_led_on((lv_obj_t*)Obj);
		} else {
			lv_led_off((lv_obj_t*)Obj);
		}
	}

	void B4REEZStudio::SetLedBrightness(ULong Obj, Byte Brightness) {
		if (Obj == 0) return;
		lv_led_set_brightness((lv_obj_t*)Obj, (uint8_t)Brightness);
	}

	void B4REEZStudio::SetLedColor(ULong Obj, ULong Color) {
		if (Obj == 0) return;
		lv_led_set_color((lv_obj_t*)Obj, lv_color_hex((uint32_t)Color));
	}

	void B4REEZStudio::SetSpinboxValue(ULong Obj, Int Value) {
		if (Obj == 0) return;
		lv_spinbox_set_value((lv_obj_t*)Obj, (int32_t)Value);
	}

	Int B4REEZStudio::GetSpinboxValue(ULong Obj) {
		if (Obj == 0) return 0;
		return (Int)lv_spinbox_get_value((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SpinboxIncrement(ULong Obj) {
		if (Obj == 0) return;
		lv_spinbox_increment((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SpinboxDecrement(ULong Obj) {
		if (Obj == 0) return;
		lv_spinbox_decrement((lv_obj_t*)Obj);
	}

	void B4REEZStudio::SetTextareaText(ULong Obj, ArrayByte* Text) {
		if (Obj == 0 || Text == nullptr) return;
		char* buf = (char*)malloc(Text->length + 1);
		if (buf == nullptr) return;
		memcpy(buf, Text->data, Text->length);
		buf[Text->length] = '\0';
		lv_textarea_set_text((lv_obj_t*)Obj, buf);
		free(buf);
	}

	ArrayByte* B4REEZStudio::GetTextareaText(ULong Obj) {
		const char* txt = (Obj != 0) ? lv_textarea_get_text((lv_obj_t*)Obj) : "";
		if (txt == nullptr) txt = "";
		size_t len = strlen(txt);
		ArrayByte* arr = CreateStackMemoryObject(ArrayByte);
		arr->data = StackMemory::buffer + StackMemory::cp;
		arr->length = len;
		StackMemory::cp += len;
		memcpy(arr->data, txt, len);
		return arr;
	}

	void B4REEZStudio::SetKeyboardTextarea(ULong KeyboardObj, ULong TextareaObj) {
		if (KeyboardObj == 0) return;
		lv_keyboard_set_textarea((lv_obj_t*)KeyboardObj, (lv_obj_t*)TextareaObj);
	}

	ULong B4REEZStudio::AddChartSeries(ULong ChartObj, ULong Color) {
		if (ChartObj == 0) return 0;
		lv_chart_series_t* ser = lv_chart_add_series((lv_obj_t*)ChartObj, lv_color_hex((uint32_t)Color), LV_CHART_AXIS_PRIMARY_Y);
		return (ULong)ser;
	}

	void B4REEZStudio::SetChartNextValue(ULong ChartObj, ULong SeriesObj, Int Value) {
		if (ChartObj == 0 || SeriesObj == 0) return;
		lv_chart_set_next_value((lv_obj_t*)ChartObj, (lv_chart_series_t*)SeriesObj, (int32_t)Value);
	}

	void B4REEZStudio::SetTabActive(ULong TabviewObj, UInt Index, bool Animated) {
		if (TabviewObj == 0) return;
		lv_tabview_set_active((lv_obj_t*)TabviewObj, (uint32_t)Index, Animated ? LV_ANIM_ON : LV_ANIM_OFF);
	}

	void B4REEZStudio::SetStyleRadius(ULong Obj, Int Radius) {
		if (Obj == 0) return;
		lv_obj_t *obj = (lv_obj_t *)Obj;
		lv_obj_set_style_radius(obj, Radius, LV_PART_MAIN);
		lv_obj_set_style_radius(obj, Radius, LV_PART_INDICATOR);
		lv_obj_set_style_radius(obj, Radius, LV_PART_KNOB);
	}

	void B4REEZStudio::SetStyleBorder(ULong Obj, Int Width, ULong Color) {
		if (Obj == 0) return;
		lv_obj_t *obj = (lv_obj_t *)Obj;
		lv_obj_set_style_border_width(obj, Width, LV_PART_MAIN);
		lv_obj_set_style_border_color(obj, lv_color_hex((uint32_t)Color), LV_PART_MAIN);
		lv_obj_set_style_border_opa(obj, LV_OPA_COVER, LV_PART_MAIN);
	}

	void B4REEZStudio::SetStyleBgColor(ULong Obj, ULong Color) {
		if (Obj == 0) return;
		lv_obj_t *obj = (lv_obj_t *)Obj;
		lv_obj_set_style_bg_color(obj, lv_color_hex((uint32_t)Color), LV_PART_MAIN);
		lv_obj_set_style_bg_opa(obj, LV_OPA_COVER, LV_PART_MAIN);
		lv_obj_set_style_bg_grad_dir(obj, LV_GRAD_DIR_NONE, LV_PART_MAIN);
	}

	void B4REEZStudio::SetStyleBgGrad(ULong Obj, ULong TopColor, ULong BottomColor) {
		if (Obj == 0) return;
		lv_obj_t *obj = (lv_obj_t *)Obj;
		lv_obj_set_style_bg_color(obj, lv_color_hex((uint32_t)TopColor), LV_PART_MAIN);
		lv_obj_set_style_bg_grad_color(obj, lv_color_hex((uint32_t)BottomColor), LV_PART_MAIN);
		lv_obj_set_style_bg_grad_dir(obj, LV_GRAD_DIR_VER, LV_PART_MAIN);
		lv_obj_set_style_bg_opa(obj, LV_OPA_COVER, LV_PART_MAIN);
	}

	void B4REEZStudio::SetStyleOutline(ULong Obj, Int Width, ULong Color, Int Pad) {
		if (Obj == 0) return;
		lv_obj_t *obj = (lv_obj_t *)Obj;
		lv_obj_set_style_outline_width(obj, Width, LV_PART_MAIN);
		lv_obj_set_style_outline_color(obj, lv_color_hex((uint32_t)Color), LV_PART_MAIN);
		lv_obj_set_style_outline_pad(obj, Pad, LV_PART_MAIN);
		lv_obj_set_style_outline_opa(obj, LV_OPA_COVER, LV_PART_MAIN);
	}

	void B4REEZStudio::SetImageSrc(ULong Obj, ULong ImgSrc) {
		if (Obj == 0 || ImgSrc == 0) return;
		lv_image_set_src((lv_obj_t *)Obj, (const void *)ImgSrc);
	}

	/**
	 * Zero Lookup Array as direct switch statement:
	 * Compiler turns it into a compact jump table in Flash with no separate array variable to maintain.
	 */
	void B4REEZStudio::SetLabelSymbol(ULong Obj, Byte SymbolId, ArrayByte* Text) {
		if (Obj == 0) return;
		const char* sym = "";
		switch (SymbolId) {
			case SYM_AUDIO:         sym = LV_SYMBOL_AUDIO; break;
			case SYM_VIDEO:         sym = LV_SYMBOL_VIDEO; break;
			case SYM_LIST:          sym = LV_SYMBOL_LIST; break;
			case SYM_OK:            sym = LV_SYMBOL_OK; break;
			case SYM_CLOSE:         sym = LV_SYMBOL_CLOSE; break;
			case SYM_POWER:         sym = LV_SYMBOL_POWER; break;
			case SYM_SETTINGS:      sym = LV_SYMBOL_SETTINGS; break;
			case SYM_HOME:          sym = LV_SYMBOL_HOME; break;
			case SYM_DOWNLOAD:      sym = LV_SYMBOL_DOWNLOAD; break;
			case SYM_DRIVE:         sym = LV_SYMBOL_DRIVE; break;
			case SYM_REFRESH:       sym = LV_SYMBOL_REFRESH; break;
			case SYM_MUTE:          sym = LV_SYMBOL_MUTE; break;
			case SYM_VOLUME_MID:    sym = LV_SYMBOL_VOLUME_MID; break;
			case SYM_VOLUME_MAX:    sym = LV_SYMBOL_VOLUME_MAX; break;
			case SYM_IMAGE:         sym = LV_SYMBOL_IMAGE; break;
			case SYM_TINT:          sym = LV_SYMBOL_TINT; break;
			case SYM_PREV:          sym = LV_SYMBOL_PREV; break;
			case SYM_PLAY:          sym = LV_SYMBOL_PLAY; break;
			case SYM_PAUSE:         sym = LV_SYMBOL_PAUSE; break;
			case SYM_STOP:          sym = LV_SYMBOL_STOP; break;
			case SYM_NEXT:          sym = LV_SYMBOL_NEXT; break;
			case SYM_EJECT:         sym = LV_SYMBOL_EJECT; break;
			case SYM_LEFT:          sym = LV_SYMBOL_LEFT; break;
			case SYM_RIGHT:         sym = LV_SYMBOL_RIGHT; break;
			case SYM_PLUS:          sym = LV_SYMBOL_PLUS; break;
			case SYM_MINUS:         sym = LV_SYMBOL_MINUS; break;
			case SYM_EYE_OPEN:      sym = LV_SYMBOL_EYE_OPEN; break;
			case SYM_EYE_CLOSE:     sym = LV_SYMBOL_EYE_CLOSE; break;
			case SYM_WARNING:       sym = LV_SYMBOL_WARNING; break;
			case SYM_SHUFFLE:       sym = LV_SYMBOL_SHUFFLE; break;
			case SYM_UP:            sym = LV_SYMBOL_UP; break;
			case SYM_DOWN:          sym = LV_SYMBOL_DOWN; break;
			case SYM_LOOP:          sym = LV_SYMBOL_LOOP; break;
			case SYM_DIRECTORY:     sym = LV_SYMBOL_DIRECTORY; break;
			case SYM_UPLOAD:        sym = LV_SYMBOL_UPLOAD; break;
			case SYM_CALL:          sym = LV_SYMBOL_CALL; break;
			case SYM_CUT:           sym = LV_SYMBOL_CUT; break;
			case SYM_COPY:          sym = LV_SYMBOL_COPY; break;
			case SYM_SAVE:          sym = LV_SYMBOL_SAVE; break;
			case SYM_CHARGE:        sym = LV_SYMBOL_CHARGE; break;
			case SYM_PASTE:         sym = LV_SYMBOL_PASTE; break;
			case SYM_BELL:          sym = LV_SYMBOL_BELL; break;
			case SYM_KEYBOARD:      sym = LV_SYMBOL_KEYBOARD; break;
			case SYM_GPS:           sym = LV_SYMBOL_GPS; break;
			case SYM_FILE:          sym = LV_SYMBOL_FILE; break;
			case SYM_WIFI:          sym = LV_SYMBOL_WIFI; break;
			case SYM_BATTERY_FULL:  sym = LV_SYMBOL_BATTERY_FULL; break;
			case SYM_BATTERY_3:     sym = LV_SYMBOL_BATTERY_3; break;
			case SYM_BATTERY_2:     sym = LV_SYMBOL_BATTERY_2; break;
			case SYM_BATTERY_1:     sym = LV_SYMBOL_BATTERY_1; break;
			case SYM_BATTERY_EMPTY: sym = LV_SYMBOL_BATTERY_EMPTY; break;
			case SYM_USB:           sym = LV_SYMBOL_USB; break;
			case SYM_BLUETOOTH:     sym = LV_SYMBOL_BLUETOOTH; break;
			case SYM_TRASH:         sym = LV_SYMBOL_TRASH; break;
			case SYM_EDIT:          sym = LV_SYMBOL_EDIT; break;
			case SYM_BACKSPACE:     sym = LV_SYMBOL_BACKSPACE; break;
			case SYM_SD_CARD:       sym = LV_SYMBOL_SD_CARD; break;
			case SYM_NEW_LINE:      sym = LV_SYMBOL_NEW_LINE; break;
			case SYM_DUMMY:         sym = LV_SYMBOL_DUMMY; break;
			default: break;
		}
		lv_obj_t *target = (lv_obj_t *)Obj;
		if (!lv_obj_check_type(target, &lv_label_class)) {
			uint32_t cnt = lv_obj_get_child_count(target);
			for (uint32_t i = 0; i < cnt; i++) {
				lv_obj_t *child = lv_obj_get_child(target, i);
				if (lv_obj_check_type(child, &lv_label_class)) {
					target = child;
					break;
				}
			}
			if (!lv_obj_check_type(target, &lv_label_class)) return;
		}
		char buf[96];
		size_t symLen = strlen(sym);
		size_t txtLen = (Text != NULL && Text->length > 0) ? (size_t)Text->length : 0;
		if (symLen + txtLen >= sizeof(buf)) {
			txtLen = sizeof(buf) - symLen - 1;
		}
		memcpy(buf, sym, symLen);
		if (txtLen > 0) {
			memcpy(buf + symLen, Text->data, txtLen);
		}
		buf[symLen + txtLen] = '\0';
		lv_label_set_text(target, buf);

	}

	/**
	 * CUSTOM WIDGETS see rHMITiles
	 */

}
