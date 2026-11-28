<?xml version="1.0" encoding="UTF-8"?>
<p:declare-step xmlns:p="http://www.w3.org/ns/xproc"
  xmlns:c="http://www.w3.org/ns/xproc-step" version="3.1"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns="http://wendellpiez.com/ns/xMNML"
  xmlns:mnml="http://wendellpiez.com/ns/xMNML">
  
  <!--
  Input: a LAYERS instance
  Result: a copy of the source 'region' elements embedded
    'regions' are specifications over layers that define how layer members are to be ordered
  For example, a LMNL document might provide two overlapping hierarchies, with the
  result of this pipeline showing specifications for both, separately.  

  -->

  <!--  
  TODO TESTING 20261127:
  
  - XProc testing throughput
  - test a pathological case?
  [a} ... [z} ... {a] ... {z]
  
  - pipeline testing local copies
    - validates given LAYERS or LMNL input
    - produces results for inspection
    -->
  
  <p:input port="source"/>
  
  <p:output port="result"/>
  
  <!-- Accepting any input, but expect no satisfaction from anything but a mnml:LAYERS instance-->
  
  
  <!-- TODO: xspec to show any other input returns its source, unchanged -->
  
  
  <p:identity name="layers"/>
  
  <!-- Producing a mnml:region -->
  <p:xslt name="regions">
    <p:with-input port="stylesheet" href="ohco-assess.xsl"/>
  </p:xslt>
  
  <!-- Exploding it into OHCOs by processing it in mode -->
  <p:xslt name="ohco-regions" initial-mode="finding-hierarchies">
    <p:with-input port="stylesheet" href="ohco-assess.xsl"/>
  </p:xslt>
  
  <!-- Reducing these to OHCO elements - nb we could have a sequence here -->
  <p:xslt name="ohco-elements" initial-mode="region-ohco">
    <p:with-input port="stylesheet" href="ohco-assess.xsl"/>
  </p:xslt>
  
  <!-- Inserting them into the incoming document -->
  <p:insert match="/mnml:LAYERS">
    <p:with-input port="insertion" pipe="result@ohco-elements"/>
    <p:with-input port="source"    pipe="result@layers"/>
  </p:insert>
  
  <!-- Inserting the whole 'regions' map as well, for the record -->
  <p:insert match="/mnml:LAYERS">
    <p:with-input port="insertion" pipe="result@regions"/>
  </p:insert>
  
</p:declare-step>