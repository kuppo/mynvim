---@meta
ls = require("luasnip")

ai = require("luasnip.nodes.absolute_indexer")
c = ls.choice_node
conds = require("luasnip.extras.expand_conditions")
d = ls.dynamic_node
dl = extras.dynamic_lambda
events = require("luasnip.util.events")
extras = require("luasnip.extras")
f = ls.function_node
fmt = require("luasnip.extras.fmt").fmt
fmta = require("luasnip.extras.fmt").fmta
i = ls.insert_node
isn = ls.indent_snippet_node
k = require("luasnip.nodes.key_indexer").new_key
l = extras.lambda
m = extras.match
ms = ls.multi_snippet
n = extras.nonempty
opt = require("luasnip.nodes.optional_arg")
p = extras.partial
parse = require("luasnip.util.parser").parse_snippet
postfix = require("luasnip.extras.postfix").postfix
r = ls.restore_node
rep = extras.rep
s = ls.snippet
sn = ls.snippet_node
t = ls.text_node
types = require("luasnip.util.types")

ls.filetype_extend("cpp", { "c" })
