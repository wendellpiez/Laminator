# LAYERS model

LAYERS stands for Layered Assembly of Enumerated Range Sequences

Here, find XSLTs and XProc pipelines implementing processing over the LAYERS model

Note that most of the kinds of manipulation at the LAYERS level will be more or less straightforward XSLT and don't require hard thinking. Facility with XSLT makes it all easier.

The LAYERS model (in comparison to the 'raw' xMNML tagging) is well suited for operations handling range families, but not manipulating contents. This includes analysis and reporting as well as certain kinds of validation.

Because data can be converted back into tags from LAYERS, it can also be an easy way to filter or transpose ranges and range families (types).

## Generic converters - to and from LAYERS

Generic pipelines can be used to create LAYERS representations (of XML, LMNL or other inputs).

At the other extreme, operations for families of markup practice can be customized at a micro level.

In this repo (so far) providing for generic operations -

-  XML in - as xMNML Layers
-  xMNML in (any MNML LMNL)
-  xMNML out - often the best route to further serialization including XML serialization
-  sawteeth (LMNL) out
-  xMNML build - pipeline producing either xMNML or LMNL (sawteeth) - for using as a step
-  merge-layers.xsl - basic so far, to be tested and tried

## Hierarchy discovery

Additionally, Assaying LAYERS

- Produces a 'regions' representation of a document - a map showing range types (families), with overlaps
- Provides support for inferencing (auto-detection) of hierarchical structures latent in arbitrary markup instances
