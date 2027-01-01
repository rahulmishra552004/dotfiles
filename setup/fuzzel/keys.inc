    if (wayl->pending_j) {
        timerfd_settime(wayl->j_fd, 0, &(struct itimerspec){0}, NULL);
        wayl->pending_j = false;
        if (!mods && sym == XKB_KEY_k) {
            prompt_set_normal(wayl->prompt, true);
            wayl_refresh(wayl);
            return;
        }
        commit_j(wayl);
    }
    if (prompt_normal(wayl->prompt)) {
        if (!mods) {
            switch (sym) {
            case XKB_KEY_i:
                repeat_stop(&seat->kbd.repeat, -1);
                prompt_set_normal(wayl->prompt, false);
                wayl_refresh(wayl);
                return;
            case XKB_KEY_h: sym = XKB_KEY_Left; break;
            case XKB_KEY_j: sym = XKB_KEY_Down; break;
            case XKB_KEY_k: sym = XKB_KEY_Up; break;
            case XKB_KEY_l: sym = XKB_KEY_Right; break;
            case XKB_KEY_BackSpace: case XKB_KEY_Delete: return;
            default: break;
            }
        }
        if (xkb_keysym_to_utf32(sym) >= 32)
            return;
    } else if (!mods && sym == XKB_KEY_j && wl_keyboard != NULL &&
               compose_status == XKB_COMPOSE_NOTHING) {
        const struct itimerspec delay = {.it_value.tv_nsec = 300000000};
        if (timerfd_settime(wayl->j_fd, 0, &delay, NULL) == 0) {
            wayl->pending_j = true;
            goto maybe_repeat;
        }
    }
