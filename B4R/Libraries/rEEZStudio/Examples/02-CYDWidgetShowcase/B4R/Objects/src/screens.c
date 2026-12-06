#include <string.h>

#include "screens.h"
#include "images.h"
#include "fonts.h"
#include "actions.h"
#include "vars.h"
#include "styles.h"
#include "ui.h"

#include <string.h>

objects_t objects;

//
// Event handlers
//

lv_obj_t *tick_value_change_obj;

//
// Screens
//

void create_screen_main() {
    lv_obj_t *obj = lv_obj_create(0);
    objects.main = obj;
    lv_obj_set_pos(obj, 0, 0);
    lv_obj_set_size(obj, 320, 240);
    {
        lv_obj_t *parent_obj = obj;
        {
            // lbl_p1_title
            lv_obj_t *obj = lv_label_create(parent_obj);
            objects.lbl_p1_title = obj;
            lv_obj_set_pos(obj, 0, 4);
            lv_obj_set_size(obj, 320, 28);
            lv_obj_set_style_text_font(obj, &lv_font_montserrat_16, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_color(obj, lv_color_hex(0x212121), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_align(obj, LV_TEXT_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_align(obj, LV_ALIGN_DEFAULT, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_label_set_text(obj, "1. Buttons & Toggles");
        }
        {
            // btn_p1_click
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p1_click = obj;
            lv_obj_set_pos(obj, 20, 45);
            lv_obj_set_size(obj, 130, 40);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Click Me");
                }
            }
        }
        {
            // btn_p1_toggle
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p1_toggle = obj;
            lv_obj_set_pos(obj, 170, 45);
            lv_obj_set_size(obj, 130, 40);
            lv_obj_add_flag(obj, LV_OBJ_FLAG_CHECKABLE);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Toggle");
                }
            }
        }
        {
            // sw_p1_test
            lv_obj_t *obj = lv_switch_create(parent_obj);
            objects.sw_p1_test = obj;
            lv_obj_set_pos(obj, 45, 110);
            lv_obj_set_size(obj, 60, 30);
        }
        {
            // ckh_p1_test
            lv_obj_t *obj = lv_checkbox_create(parent_obj);
            objects.ckh_p1_test = obj;
            lv_obj_set_pos(obj, 170, 113);
            lv_obj_set_size(obj, 130, 20);
            lv_checkbox_set_text_static(obj, "Enable Option");
        }
        {
            // btn_p1_next
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p1_next = obj;
            lv_obj_set_pos(obj, 230, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Next >");
                }
            }
        }
    }
    
    tick_screen_main();
}

void tick_screen_main() {
}

void create_screen_sliders() {
    lv_obj_t *obj = lv_obj_create(0);
    objects.sliders = obj;
    lv_obj_set_pos(obj, 0, 0);
    lv_obj_set_size(obj, 320, 240);
    {
        lv_obj_t *parent_obj = obj;
        {
            // btn_p2_prev
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p2_prev = obj;
            lv_obj_set_pos(obj, 0, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "< Prev");
                }
            }
        }
        {
            // lbl_p2_title
            lv_obj_t *obj = lv_label_create(parent_obj);
            objects.lbl_p2_title = obj;
            lv_obj_set_pos(obj, 0, 4);
            lv_obj_set_size(obj, 320, 28);
            lv_obj_set_style_text_font(obj, &lv_font_montserrat_16, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_color(obj, lv_color_hex(0x212121), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_align(obj, LV_TEXT_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_align(obj, LV_ALIGN_DEFAULT, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_label_set_text(obj, "2. Sliders, Bar & Arc");
        }
        {
            // sld_p2_val
            lv_obj_t *obj = lv_slider_create(parent_obj);
            objects.sld_p2_val = obj;
            lv_obj_set_pos(obj, 20, 50);
            lv_obj_set_size(obj, 180, 18);
            lv_slider_set_value(obj, 50, LV_ANIM_OFF);
        }
        {
            // bar_p2_val
            lv_obj_t *obj = lv_bar_create(parent_obj);
            objects.bar_p2_val = obj;
            lv_obj_set_pos(obj, 20, 95);
            lv_obj_set_size(obj, 180, 22);
            lv_bar_set_value(obj, 50, LV_ANIM_OFF);
        }
        {
            // led_p2_status
            lv_obj_t *obj = lv_led_create(parent_obj);
            objects.led_p2_status = obj;
            lv_obj_set_pos(obj, 95, 140);
            lv_obj_set_size(obj, 30, 30);
            lv_led_set_color(obj, lv_color_hex(0x00cc44));
            lv_led_set_brightness(obj, 255);
        }
        {
            // arc_p2_val
            lv_obj_t *obj = lv_arc_create(parent_obj);
            objects.arc_p2_val = obj;
            lv_obj_set_pos(obj, 215, 48);
            lv_obj_set_size(obj, 90, 90);
            lv_arc_set_value(obj, 50);
        }
        {
            // btn_p2_next
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p2_next = obj;
            lv_obj_set_pos(obj, 230, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Next >");
                }
            }
        }
    }
    
    tick_screen_sliders();
}

void tick_screen_sliders() {
}

void create_screen_gauges() {
    lv_obj_t *obj = lv_obj_create(0);
    objects.gauges = obj;
    lv_obj_set_pos(obj, 0, 0);
    lv_obj_set_size(obj, 320, 240);
    {
        lv_obj_t *parent_obj = obj;
        {
            // btn_p3_prev
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p3_prev = obj;
            lv_obj_set_pos(obj, 0, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "< Prev");
                }
            }
        }
        {
            // lbl_p3_title
            lv_obj_t *obj = lv_label_create(parent_obj);
            objects.lbl_p3_title = obj;
            lv_obj_set_pos(obj, 0, 4);
            lv_obj_set_size(obj, 320, 28);
            lv_obj_set_style_text_font(obj, &lv_font_montserrat_16, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_color(obj, lv_color_hex(0x212121), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_align(obj, LV_TEXT_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_align(obj, LV_ALIGN_DEFAULT, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_label_set_text(obj, "3. Scale & Spinbox");
        }
        {
            // scl_p3_gauge
            lv_obj_t *obj = lv_scale_create(parent_obj);
            objects.scl_p3_gauge = obj;
            lv_obj_set_pos(obj, 15, 42);
            lv_obj_set_size(obj, 150, 150);
            lv_scale_set_mode(obj, LV_SCALE_MODE_ROUND_INNER);
            lv_scale_set_range(obj, 10, 30);
            lv_scale_set_angle_range(obj, 270);
            lv_scale_set_rotation(obj, 135);
            lv_scale_set_total_tick_count(obj, 21);
            lv_scale_set_major_tick_every(obj, 5);
            lv_scale_set_label_show(obj, true);
            {
                lv_obj_t *parent_obj = obj;
                {
                    // line_p3_needle
                    lv_obj_t *obj = lv_line_create(parent_obj);
                    objects.line_p3_needle = obj;
                    lv_obj_set_style_line_width(obj, 3, LV_PART_MAIN | LV_STATE_CHECKED);
                    lv_obj_set_style_line_color(obj, lv_color_hex(0xff0000), LV_PART_MAIN | LV_STATE_CHECKED);
                    lv_scale_set_line_needle_value(parent_obj, obj, 0, 0);
                }
            }
        }
        {
            // spb_p3_val
            lv_obj_t *obj = lv_spinbox_create(parent_obj);
            objects.spb_p3_val = obj;
            lv_obj_set_pos(obj, 195, 65);
            lv_obj_set_size(obj, 90, 38);
            lv_spinbox_set_digit_format(obj, 2, 0);
            lv_spinbox_set_range(obj, 10, 30);
            lv_spinbox_set_rollover(obj, false);
            lv_spinbox_set_step(obj, 1);
            lv_spinbox_set_value(obj, 0);
        }
        {
            // btn_p3_dec
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p3_dec = obj;
            lv_obj_set_pos(obj, 195, 115);
            lv_obj_set_size(obj, 40, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_obj_set_style_text_font(obj, &lv_font_montserrat_14, LV_PART_MAIN | LV_STATE_CHECKED);
                    lv_obj_set_style_text_opa(obj, 255, LV_PART_MAIN | LV_STATE_CHECKED);
                    lv_label_set_text_static(obj, "-");
                }
            }
        }
        {
            // btn_p3_inc
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p3_inc = obj;
            lv_obj_set_pos(obj, 245, 115);
            lv_obj_set_size(obj, 40, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "+");
                }
            }
        }
        {
            // btn_p3_next
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p3_next = obj;
            lv_obj_set_pos(obj, 230, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Next >");
                }
            }
        }
    }
    
    tick_screen_gauges();
}

void tick_screen_gauges() {
}

void create_screen_lists() {
    lv_obj_t *obj = lv_obj_create(0);
    objects.lists = obj;
    lv_obj_set_pos(obj, 0, 0);
    lv_obj_set_size(obj, 320, 240);
    {
        lv_obj_t *parent_obj = obj;
        {
            // btn_p4_prev
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p4_prev = obj;
            lv_obj_set_pos(obj, 0, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "< Prev");
                }
            }
        }
        {
            // lbl_p4_title
            lv_obj_t *obj = lv_label_create(parent_obj);
            objects.lbl_p4_title = obj;
            lv_obj_set_pos(obj, 0, 4);
            lv_obj_set_size(obj, 320, 28);
            lv_obj_set_style_text_font(obj, &lv_font_montserrat_16, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_color(obj, lv_color_hex(0x212121), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_align(obj, LV_TEXT_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_align(obj, LV_ALIGN_DEFAULT, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_label_set_text(obj, "4. Lists & Chart");
        }
        {
            // btn_p4_next
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p4_next = obj;
            lv_obj_set_pos(obj, 230, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Next >");
                }
            }
        }
        {
            // dd_p4_mode
            lv_obj_t *obj = lv_dropdown_create(parent_obj);
            objects.dd_p4_mode = obj;
            lv_obj_set_pos(obj, 15, 42);
            lv_obj_set_size(obj, 130, 36);
            lv_dropdown_set_options_static(obj, "Auto\nHeat\nCool\nOff");
            lv_dropdown_set_selected(obj, 0);
        }
        {
            // rol_p4_room
            lv_obj_t *obj = lv_roller_create(parent_obj);
            objects.rol_p4_room = obj;
            lv_obj_set_pos(obj, 15, 88);
            lv_obj_set_size(obj, 130, 105);
            lv_roller_set_options(obj, "Living\nBedroom\nKitchen\nOffice\"", LV_ROLLER_MODE_NORMAL);
        }
        {
            // cht_p4_sensor
            lv_obj_t *obj = lv_chart_create(parent_obj);
            objects.cht_p4_sensor = obj;
            lv_obj_set_pos(obj, 160, 42);
            lv_obj_set_size(obj, 145, 150);
            lv_obj_set_style_line_width(obj, 2, LV_PART_ITEMS | LV_STATE_DEFAULT);
        }
    }
    
    tick_screen_lists();
}

void tick_screen_lists() {
}

void create_screen_input() {
    lv_obj_t *obj = lv_obj_create(0);
    objects.input = obj;
    lv_obj_set_pos(obj, 0, 0);
    lv_obj_set_size(obj, 320, 240);
    {
        lv_obj_t *parent_obj = obj;
        {
            // btn_p5_prev
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p5_prev = obj;
            lv_obj_set_pos(obj, 0, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "< Prev");
                }
            }
        }
        {
            // lbl_p5_title
            lv_obj_t *obj = lv_label_create(parent_obj);
            objects.lbl_p5_title = obj;
            lv_obj_set_pos(obj, 0, 4);
            lv_obj_set_size(obj, 320, 28);
            lv_obj_set_style_text_font(obj, &lv_font_montserrat_16, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_color(obj, lv_color_hex(0x212121), LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_text_align(obj, LV_TEXT_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_obj_set_style_align(obj, LV_ALIGN_DEFAULT, LV_PART_MAIN | LV_STATE_DEFAULT);
            lv_label_set_text(obj, "5. Textarea & Keyboard");
        }
        {
            // btn_p5_home
            lv_obj_t *obj = lv_button_create(parent_obj);
            objects.btn_p5_home = obj;
            lv_obj_set_pos(obj, 230, 204);
            lv_obj_set_size(obj, 90, 36);
            {
                lv_obj_t *parent_obj = obj;
                {
                    lv_obj_t *obj = lv_label_create(parent_obj);
                    lv_obj_set_pos(obj, 0, 0);
                    lv_obj_set_size(obj, LV_SIZE_CONTENT, LV_SIZE_CONTENT);
                    lv_obj_set_style_align(obj, LV_ALIGN_CENTER, LV_PART_MAIN | LV_STATE_DEFAULT);
                    lv_label_set_text_static(obj, "Home");
                }
            }
        }
        {
            // ta_p5_input
            lv_obj_t *obj = lv_textarea_create(parent_obj);
            objects.ta_p5_input = obj;
            lv_obj_set_pos(obj, 15, 36);
            lv_obj_set_size(obj, 290, 38);
            lv_textarea_set_max_length(obj, 128);
            lv_textarea_set_one_line(obj, false);
            lv_textarea_set_password_mode(obj, false);
        }
        {
            // kb_p5_keys
            lv_obj_t *obj = lv_keyboard_create(parent_obj);
            objects.kb_p5_keys = obj;
            lv_obj_set_pos(obj, 0, 80);
            lv_obj_set_size(obj, 320, 120);
            lv_obj_set_style_align(obj, LV_ALIGN_DEFAULT, LV_PART_MAIN | LV_STATE_DEFAULT);
        }
    }
    
    tick_screen_input();
}

void tick_screen_input() {
}

typedef void (*tick_screen_func_t)();
tick_screen_func_t tick_screen_funcs[] = {
    tick_screen_main,
    tick_screen_sliders,
    tick_screen_gauges,
    tick_screen_lists,
    tick_screen_input,
};
void tick_screen(int screen_index) {
    if (screen_index >= 0 && screen_index < 5) {
        tick_screen_funcs[screen_index]();
    }
}
void tick_screen_by_id(enum ScreensEnum screenId) {
    tick_screen(screenId - 1);
}

//
// Fonts
//

ext_font_desc_t fonts[] = {
#if LV_FONT_MONTSERRAT_8
    { "MONTSERRAT_8", &lv_font_montserrat_8 },
#endif
#if LV_FONT_MONTSERRAT_10
    { "MONTSERRAT_10", &lv_font_montserrat_10 },
#endif
#if LV_FONT_MONTSERRAT_12
    { "MONTSERRAT_12", &lv_font_montserrat_12 },
#endif
#if LV_FONT_MONTSERRAT_14
    { "MONTSERRAT_14", &lv_font_montserrat_14 },
#endif
#if LV_FONT_MONTSERRAT_16
    { "MONTSERRAT_16", &lv_font_montserrat_16 },
#endif
#if LV_FONT_MONTSERRAT_18
    { "MONTSERRAT_18", &lv_font_montserrat_18 },
#endif
#if LV_FONT_MONTSERRAT_20
    { "MONTSERRAT_20", &lv_font_montserrat_20 },
#endif
#if LV_FONT_MONTSERRAT_22
    { "MONTSERRAT_22", &lv_font_montserrat_22 },
#endif
#if LV_FONT_MONTSERRAT_24
    { "MONTSERRAT_24", &lv_font_montserrat_24 },
#endif
#if LV_FONT_MONTSERRAT_26
    { "MONTSERRAT_26", &lv_font_montserrat_26 },
#endif
#if LV_FONT_MONTSERRAT_28
    { "MONTSERRAT_28", &lv_font_montserrat_28 },
#endif
#if LV_FONT_MONTSERRAT_30
    { "MONTSERRAT_30", &lv_font_montserrat_30 },
#endif
#if LV_FONT_MONTSERRAT_32
    { "MONTSERRAT_32", &lv_font_montserrat_32 },
#endif
#if LV_FONT_MONTSERRAT_34
    { "MONTSERRAT_34", &lv_font_montserrat_34 },
#endif
#if LV_FONT_MONTSERRAT_36
    { "MONTSERRAT_36", &lv_font_montserrat_36 },
#endif
#if LV_FONT_MONTSERRAT_38
    { "MONTSERRAT_38", &lv_font_montserrat_38 },
#endif
#if LV_FONT_MONTSERRAT_40
    { "MONTSERRAT_40", &lv_font_montserrat_40 },
#endif
#if LV_FONT_MONTSERRAT_42
    { "MONTSERRAT_42", &lv_font_montserrat_42 },
#endif
#if LV_FONT_MONTSERRAT_44
    { "MONTSERRAT_44", &lv_font_montserrat_44 },
#endif
#if LV_FONT_MONTSERRAT_46
    { "MONTSERRAT_46", &lv_font_montserrat_46 },
#endif
#if LV_FONT_MONTSERRAT_48
    { "MONTSERRAT_48", &lv_font_montserrat_48 },
#endif
};

//
// Color themes
//

uint32_t active_theme_index = 0;

//
//
//

void create_screens() {

// Set default LVGL theme
    lv_display_t *dispp = lv_display_get_default();
    lv_theme_t *theme = lv_theme_default_init(dispp, lv_palette_main(LV_PALETTE_BLUE), lv_palette_main(LV_PALETTE_RED), false, LV_FONT_DEFAULT);
    lv_display_set_theme(dispp, theme);
    
    // Initialize screens
    // Create screens
    create_screen_main();
    create_screen_sliders();
    create_screen_gauges();
    create_screen_lists();
    create_screen_input();
}