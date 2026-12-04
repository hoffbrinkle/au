# Copyright 2026 Aurora Operations, Inc.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

"""Build rules for the `//au` package."""

load("@rules_cc//cc:defs.bzl", "cc_library")
load("@rules_cc//cc/common:cc_common.bzl", "cc_common")
load("@rules_cc//cc/common:cc_info.bzl", "CcInfo")

def _cc_reexport_impl(ctx):
    return [
        cc_common.merge_cc_infos(
            direct_cc_infos = [target[CcInfo] for target in ctx.attr.exports],
        ),
    ]

cc_reexport = rule(
    implementation = _cc_reexport_impl,
    doc = """Lets its dependents include the headers of every target in `exports`.

A `cc_library` only offers its dependents the headers in its own `hdrs`.  Headers that reach a
dependent through `deps` alone are off limits to it, and `layering_check` turns including one into
a build error.  This rule is the opt-in alternative: a single label that offers the headers of
several targets, while each header stays in the `hdrs` of exactly one of them.
""",
    attrs = {
        "exports": attr.label_list(
            doc = "The targets whose headers a dependent of this target may include.",
            providers = [CcInfo],
        ),
    },
    provides = [CcInfo],
)

def cc_library_with_exports(name, exports, visibility = None, **kwargs):
    """A `cc_library` whose dependents may also include the headers of `exports`.

    Args:
        name: The label that dependents use.
        exports: The targets whose headers a dependent may include, on top of this library's own
            `hdrs`.
        visibility: The visibility of `name`.
        **kwargs: Everything else that describes the library itself, such as `hdrs` and `deps`.
    """
    own_hdrs = name + "_own_hdrs"
    cc_library(
        name = own_hdrs,
        visibility = ["//visibility:private"],
        **kwargs
    )
    cc_reexport(
        name = name,
        visibility = visibility,
        exports = [":" + own_hdrs] + exports,
    )
