/* SPDX-License-Identifier: GPL-2.0-or-later
 * Based on Hisashi Nakai's Compiler examples (see NOTICE.md).
 * Copyright (C) 2007 Hisashi Nakai
 * Copyright (C) 2026 Sanada Euki
 * Modified by calc_dot contributors on 2026-12-12.
 * License notices restored 2026-12-13. No warranty. See LICENSE.
 */
#include "value.h"

Value val_from_int(int payload) {
  return (Value){.type = VAL_INT, .integer = payload};
}

Value val_from_double(double payload) {
  return (Value){.type = VAL_REAL, .real = payload};
}
