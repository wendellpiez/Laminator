# LAYER ASSAYER

For a Laminator xMNML LAYERS model, the Layer Assayer returns the range type subgroups whose ranges can be rendered as clean hierarchies, as showing no overlap among any members or member types.

A clean hierarchy is an OHCO ("Ordered Hierarchy of Content Objects" per Renear, Mylonas et al).

That is: for an arbitrary LMNL document, the assayer returns lists of range types that can be rendered together as OHCO structures.

With this information, the assayer is also capable of configuring transformations that reduce the LMNL documents into hierarchies or XML representations, by filtering (or otherwise accommodating) range types found to overlap other range types.

Any given LMNL document may return multiple such sequences, depending on the pervasiveness of overlap among its types.

## Problem sketch

For example, the small Robert Frost sample

```
[excerpt [author}Robert Frost{][date}1915{][title}The Housekeeper{] }
[s}[l [n}144{]}He manages to keep the upper hand{l]
[l [n}145{]}On his own farm.{s] [s}He's boss.{s] [s}But as to hens:{l]
[l [n}146{]}We fence our flowers in and the hens range.{l]{s]
{excerpt]
```

This produces two lists, `['excerpt','s']` and `['excerpt', 'l']`. No list includes both `s` and `l` because they are found to overlap, so cannot be in the same OHCO without splitting the ranges between container elements, using milestone markers, or otherwise deferring.

### Scaling

The count of possible subgroups of range types explodes combinatorially in proportion to the number of range types (or more narrowly, the number of range types showing overlap with others).

That is (excluding the empty list), three range subtypes `a`, `b` and `c` will yield seven (7) subgroups ( 2^3 - 1 ):

```
['a','b','c']
['b','c']
['a','c']
['a','b']
['c']
['b']
['a']
```

Four (4) range types produce 15 subgroupings; 10 range types produce 1023 subgroupings, etc.

Accordingly, the Assayer does not quite brute-force the problem. It works by recursive subgrouping, but only until it finds OHCOs, forgoing checking any of its subgroups. Because all subgroups of an OHCO are also OHCO, they can be skipped, as already implicit.

Thus the performance depends on the *latent ordering* of your ranges into hierarchies (more or less, the more hierarchy, the better). Code them accordingly!

Curious readers might be interested to know that Dino Buzzetti told us the secrets of mastering overlap are in Group Theory.

## Implementation strategy

Originally the plan was to use XPath map objects and process these with functions.

But the irresistable pull of XML and XSLT exerted itself, and soon enough, XML emerged, with templates. It is not as concise as pure XPath but it works, and is easy to read and specify.

The XSLT over XML might be as performant as pure XPath, or maybe not (we still have much to learn) -- or in the real world, performance may be adequate in any case. The XML is clearer to code to, because a `region` element (with its multiple `ranges` element children) is more transparent and obvious than a corresponding map object.

If there is a need to improve performance of the Assayer, the first obvious attempt could implement template (or mode) `find-hierarchies` to work with the map object returned by function `mnml:LAYERS-region` (at time of writing). The second attempt could refactor this as a `fold-left()`.

For now - read the XSLT. Its named templates and modes provide different entry points for processing xMNML LAYERS and their `region` elements.

## Region declaration semantics

A LAYERS region looks like this (for the Milton sample):

```
<region xmlns="http://wendellpiez.com/ns/xMNML">
  <ranges gi="excerpt" />
  <ranges gi="s" />
  <ranges gi="l" overlaps="phr np" />
  <ranges gi="phr" overlaps="l np" />
  <ranges gi="np" overlaps="l phr np" />
</region>
```

This can be reduced (by operation of the Assayer) to two regions showing no overlap:

```
<region xmlns="http://wendellpiez.com/ns/xMNML">
  <ranges gi="excerpt" />
  <ranges gi="s" />
  <ranges gi="phr" />
</region>
<region xmlns="http://wendellpiez.com/ns/xMNML">
  <ranges gi="excerpt" />
  <ranges gi="s" />
  <ranges gi="l" />
</region>  
```

(Note: unlike the Frost example given above, this map for the Milton sample shows there is no overlap between `s` and `l` ranges, in the MNML source.)

Notice that each of the regions is discrete and does not show if it overlaps any others (as they do in this instance). Overlap is a property of range sets (whether one or more types) when aggregated, not of range families or types themselves. (Of course a schema might stipulate differently, and relating these elements is also something easily done at a higher level.)

For the same reason, no region contains `np` ranges, which in this example shows "sibling rivalry" ("self-overlap") - since somewhere an `np` overlaps another `np` (at least), they cannot be included together in a clean hierarchy (in this document).

The problematic range types exhibiting sibling rivalry can be found easily enough in the `region` element as (XPath) `child::ranges[contains-token(@overlaps,@gi)]`.

## OHCO declaration: concise form

`region` elements with no overlap can be rewritten (here are the same two regions):

```
<ohco ranges="excerpt s phr"/>
<ohco ranges="excerpt s l"/>
```

## How to use the Assayer

Either XProc, or bare XSLT, can be used as a harness. A LAYERS document  (as provided by the Laminator parse toolchain) must be provided as input.


---
wap 20261124-20261129
