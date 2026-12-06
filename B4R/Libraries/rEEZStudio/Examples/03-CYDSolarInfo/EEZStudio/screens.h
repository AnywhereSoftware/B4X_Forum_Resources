#ifndef EEZ_LVGL_UI_SCREENS_H
#define EEZ_LVGL_UI_SCREENS_H

#include <lvgl.h>

#ifdef __cplusplus
extern "C" {
#endif

// Screens

enum ScreensEnum {
    _SCREEN_ID_FIRST = 1,
    SCREEN_ID_MAIN = 1,
    SCREEN_ID_SLIDERS = 2,
    SCREEN_ID_GAUGES = 3,
    SCREEN_ID_LISTS = 4,
    SCREEN_ID_INPUT = 5,
    _SCREEN_ID_LAST = 5
};

typedef struct _objects_t {
    lv_obj_t *main;
    lv_obj_t *sliders;
    lv_obj_t *gauges;
    lv_obj_t *lists;
    lv_obj_t *input;
    lv_obj_t *lbl_p1_title;
    lv_obj_t *btn_p1_click;
    lv_obj_t *btn_p1_toggle;
    lv_obj_t *sw_p1_test;
    lv_obj_t *ckh_p1_test;
    lv_obj_t *btn_p1_next;
    lv_obj_t *btn_p2_prev;
    lv_obj_t *lbl_p2_title;
    lv_obj_t *sld_p2_val;
    lv_obj_t *bar_p2_val;
    lv_obj_t *led_p2_status;
    lv_obj_t *arc_p2_val;
    lv_obj_t *btn_p2_next;
    lv_obj_t *btn_p3_prev;
    lv_obj_t *lbl_p3_title;
    lv_obj_t *scl_p3_gauge;
    lv_obj_t *line_p3_needle;
    lv_obj_t *spb_p3_val;
    lv_obj_t *btn_p3_dec;
    lv_obj_t *btn_p3_inc;
    lv_obj_t *btn_p3_next;
    lv_obj_t *btn_p4_prev;
    lv_obj_t *lbl_p4_title;
    lv_obj_t *btn_p4_next;
    lv_obj_t *dd_p4_mode;
    lv_obj_t *rol_p4_room;
    lv_obj_t *cht_p4_sensor;
    lv_obj_t *btn_p5_prev;
    lv_obj_t *lbl_p5_title;
    lv_obj_t *btn_p5_home;
    lv_obj_t *ta_p5_input;
    lv_obj_t *kb_p5_keys;
} objects_t;

extern objects_t objects;

void create_screen_main();
void tick_screen_main();

void create_screen_sliders();
void tick_screen_sliders();

void create_screen_gauges();
void tick_screen_gauges();

void create_screen_lists();
void tick_screen_lists();

void create_screen_input();
void tick_screen_input();

void tick_screen_by_id(enum ScreensEnum screenId);
void tick_screen(int screen_index);

void create_screens();

#ifdef __cplusplus
}
#endif

#endif /*EEZ_LVGL_UI_SCREENS_H*/