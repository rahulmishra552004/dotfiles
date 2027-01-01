static void
commit_j(struct wayland *w)
{
    w->pending_j = false;
    prompt_insert_chars(w->prompt, "j", 1);
    matches_update_incremental(w->matches);
    matches_selected_set(w->matches, 0);
    wayl_refresh(w);
}

static bool
on_j_timeout(struct fdm *fdm, int fd, int events, void *data)
{
    struct wayland *w = data;
    uint64_t count;
    if (read(fd, &count, sizeof count) > 0 && w->pending_j)
        commit_j(w);
    return true;
}
