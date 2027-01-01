#!/bin/bash
printf '\033[2J\033[H\033[38;2;148;220;217m%s@%s\033[38;2;161;179;208m:~$ \033[38;2;237;246;255mArch Linux\033[0m\r\n' "$USER" "${HOSTNAME%%.*}"
i=0
while IFS= read -r row; do
    printf '\r\n\033[38;2;%d;%d;%dm %s\033[0m' "$((184-5*i))" "$((219-4*i))" "$((250-2*i))" "$row"
    ((++i))
done <<'ARCH'
                 -`
                .o+`
               `ooo/
              `+oooo:
             `+oooooo:
             -+oooooo+:
           `/:-:++oooo+:
          `/++++/+++++++:
         `/++++++++++++++:
        `/+++ooooooooooooo/`
       ./ooosssso++osssssso+`
      .oossssso-````/ossssss+`
     -osssssso.      :ssssssso.
    :osssssss/        osssso+++.
   /ossssssss/        +ssssooo/-
 `/ossssso+/:-        -:/+osssso+-
`+sso+:-`                 `.-/+oso:
`++:.                           `-/+/
.`                                 `/
ARCH
printf '\033[?25l'
exec sleep infinity
