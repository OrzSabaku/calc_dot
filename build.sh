#!/usr/bin/env sh

flex task.l
bison -d task.y
cc -o task task.tab.c -lfl
