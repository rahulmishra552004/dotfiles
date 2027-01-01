    struct wayland *w = seat->wayl;
    #define PRESS(n) do { keyboard_key(data,wl_keyboard,serial,0,n,1); keyboard_key(data,wl_keyboard,serial,0,n,0); } while(0)
    #define CHECK(x) do { if (!(x)) { LOG_ERR("FAIL: %s", #x); exit(1); } } while(0)
    PRESS(30); PRESS(38); // al
    PRESS(36); PRESS(37); // jk
    CHECK(prompt_normal(w->prompt) && prompt_cursor(w->prompt)==2);
    PRESS(35); CHECK(prompt_cursor(w->prompt)==1);
    PRESS(38); CHECK(prompt_cursor(w->prompt)==2);
    PRESS(36); CHECK(matches_get_match_index(w->matches)==1);
    PRESS(37); CHECK(matches_get_match_index(w->matches)==0);
    PRESS(45); CHECK(prompt_cursor(w->prompt)==2);
    PRESS(23); CHECK(!prompt_normal(w->prompt));
    PRESS(36); usleep(350000); on_j_timeout(w->fdm,w->j_fd,0,w);
    CHECK(prompt_text(w->prompt)[2]=='j');
    PRESS(36); PRESS(30);
    CHECK(prompt_text(w->prompt)[3]=='j' && prompt_text(w->prompt)[4]=='a');
    LOG_ERR("PASSED keys");
    exit(0);
