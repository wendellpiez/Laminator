# LAYER ASSAYER

For a Laminator xMNML LAYER model, the Layer Assayer returns the range type subgroups whose ranges can be rendered as clean hierarchies, by virtue of never overlapping.

A clean hierarchy is an OHCO (Ordered Hierarchy of Content Objects per Renear, Mylonas et al)

That is: for an arbitrary LMNL document, the assayer returns lists of range types that can be rendered together with no overlap.

With this information, the assayer is also capable of configuring transformations that reduce the LMNL documents into hierarchies or XML representations, by filtering (or otherwise accommodating) range types found to overlap other range types.

Any given LMNL document may return multiple such sequences.

For example, the small Robert Frost sample

```
[excerpt [author}Robert Frost{][date}1915{][title}The Housekeeper{] }
[s}[l [n}144{]}He manages to keep the upper hand{l]
[l [n}145{]}On his own farm.{s] [s}He's boss.{s] [s}But as to hens:{l]
[l [n}146{]}We fence our flowers in and the hens range.{l]{s]
{excerpt]
```

This produces two lists, ['excerpt','s'] and ['excerpt', 'l']. No list includes both `s` and `l` because they are found to overlap, so cannot be in the same OHCO without splitting or otherwise hiding.

Note: The possible subgroups of range types explodes combinatorially in proportion to the number of range types.

That is (excluding the empty list), three range subtypes 'a','b' and 'c' will yield seven (7) subgroups ( 2^3 - 1 ):

```
['a','b','c']
['b','c']
['a','c']
['a','b']
['c']
['b']
['a']
```

And four range types produce 15 subgroupings.

10 range types produce 1023 subgroupings, etc.

Accordingly, the Assayer does not quite brute-force the problem, but instead uses a recursive subgrouping algorithm that stops checking subgroups that are subsets of subgroups already found to be OHCOs.

Thus the performance depends on the *latent ordering* of your ranges into hierarchies. Code them accordingly!

Curious readers might be interested to know that Dino Buzzetti told us the secrets over mastering overlap are in Group Theory.

## Implementation strategy

Originally the plan was to use XPath map objects and process these with functions.

But the irresistable pull of XML and XSLT exerted itself, and soon enough we were using XML and templates.

The XML might be as performant (we still have much to learn) and it is arguably clearer to code to, because the 'region' object (with its multiple 'ranges') is more transparent and obvious.

A region looks like this (the Milton sample):

```
<region xmlns="http://wendellpiez.com/ns/xMNML">
  <ranges gi="excerpt" />
  <ranges gi="s" />
  <ranges gi="l" overlaps="phr np" />
  <ranges gi="phr" overlaps="l np" />
  <ranges gi="np" overlaps="l phr np" />
</region>
```

This can be reduced to two regions showing no overlap:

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

Notice the regions overlap one another, as they cover the entire document; they just show no overlap internally - each is an OHCO.

`region` elements with no overlap can be rewritten: `<ohco ranges="excerpt s phr"/>` and `<ohco ranges="excerpt s l"/>`

---
