<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  exclude-result-prefixes="#all"
  xpath-default-namespace="http://wendellpiez.com/ns/xMNML"
  xmlns="http://wendellpiez.com/ns/xMNML"
  xmlns:mnml="http://wendellpiez.com/ns/xMNML">


  <!-- Processing a LAYERS document with no mode returns a 'region' for all the ranges declared in it -->
  
  
<!-- Implementation from XProc:
  Annotate LAYERS document with 'regions'
    - all ranges (call in the unnamed mode)
    - all available OHCO ranges
      'finding-hierarchies' mode
  
  -->
  
  <!-- retrieves any ranges declared as overlapping a given value (for @rID) -->
  <xsl:key name="overlappers" match="range" use="@overlaps => tokenize('\s+')"/>

  <xsl:template match="*" mode="survey-region" as="map(*)?"/>

  <!-- Entry point for returning a map object instead of an XML 'region' element -->
  <!-- ... in case such a map (JSON) object is useful ... --> 
  <xsl:template match="LAYERS" mode="survey-region" as="map(*)">
    <xsl:sequence select="mnml:LAYERS-region(.)"/>
  </xsl:template>

  <xsl:template match="*" mode="as-xpath-map"/>

  <xsl:function name="mnml:LAYERS-region" as="map(*)">
    <xsl:param name="LAYERS" as="element(mnml:LAYERS)"/>
    <xsl:variable name="OMO">
      <xsl:apply-templates select="$LAYERS"/>
    </xsl:variable>
    <xsl:apply-templates select="$OMO/*" mode="as-xpath-map"/>
  </xsl:function>

  <xsl:template match="/*" mode="as-xpath-map" as="map(*)">
    <xsl:map>
      <xsl:apply-templates mode="#current"/>
    </xsl:map>
  </xsl:template>

  <xsl:template match="*" mode="as-xpath-map">
    <xsl:map-entry key="@gi" select="array {@overlaps => tokenize('\s+')}"/>
  </xsl:template>

  <!-- We can try producing a region for anything, but only elements with MNML ranges offer any satisfaction -->
  <xsl:template match="*">
    <region>
      <xsl:for-each-group select="//range" group-by="@gi">
        <xsl:variable name="overlapping" select="current-group()/@rID/key('overlappers', .)"/>
        <ranges gi="{ current-grouping-key() }">
          <xsl:if test="exists($overlapping)">
            <xsl:attribute name="overlaps"
              select="$overlapping/@gi => distinct-values() => string-join(' ')"/>
          </xsl:if>
        </ranges>
      </xsl:for-each-group>
    </region>
  </xsl:template>

  <!-- Input: a LAYERS document
     Result: an XPath map object representation of the document's latent OHCO structures
  
  - build OM (overlap map) structure from LAYERS instance
  
  <OMO>
    <rtype name="a" overlaps="b d"/>
    <rtype name="b" overlaps="a"/>
    <rtype name="c"/>
    <rtype name="d" overlaps="a"/>
  </OMO>
  
  no token in @overlaps is not a @name
  
  
    { 'a': ['b', 'd'], 'b': ['a'], 'c': [], 'd': ['a'] }
    
  
  - assess it  ... is-OHCO($OM) as xs:boolean
    { 'a': [], 'c': [] }
    { 'b': [], 'c': [], 'd': [] }
    i.e. every $overlap in OM?* satisfies empty($overlap)
  
  - manipulate it
      remove range types
      filter given range types
  
  - produce lists of possible OHCOs
      subgrouping recursively
      ['a', 'c'], ['b', 'c', 'd']

build XSpecs

  -->

<!-- Functionalities:
  Removing 'disruptors' i.e. range types that exhibit sibling rivalry
  Removing arbitrary range families by @gi of their ranges
  Determining if a 'regions' shows an OHCO
  Splitting out maximal subregions that test as OHCOs
    - watch out for performance on these
  -->
  
  <xsl:output indent="true"/>
  
  <xsl:template name="reduce-regions">
    <xsl:for-each select="descendant-or-self::region">
      <xsl:call-template name="remove-disruptors"/>
    </xsl:for-each>
  </xsl:template>
  
  <xsl:template name="remove-disruptors">
    <xsl:variable name="disruptors" select="descendant::ranges[contains-token(@overlaps, @gi)]"/>
    <xsl:call-template name="remove-range-families">
      <xsl:with-param name="removing" select="$disruptors/@gi/string(.)" tunnel="true"/>
    </xsl:call-template>
  </xsl:template>

  <xsl:template name="remove-range-families">
    <xsl:param as="xs:string*" name="removing" select="()" tunnel="true"/>
    <xsl:copy>
      <xsl:apply-templates select="child::ranges[not(@gi = $removing)]" mode="removing-range-families"/>
    </xsl:copy>
  </xsl:template>
  
  <xsl:mode name="removing-range-families" on-no-match="shallow-copy"/>
 
  <xsl:template match="ranges" mode="removing-range-families">
    <xsl:param as="xs:string*" name="removing" select="()" tunnel="true"/>
    <xsl:variable name="still-overlapping" select="tokenize(@overlaps, '\s+')[not(. = $removing)]"/>
    <xsl:if test="not(@gi = $removing)">
      <ranges gi="{ @gi }">
        <xsl:if test="$still-overlapping => exists()">
          <xsl:attribute name="overlaps" select="string-join($still-overlapping, ' ')"/>
        </xsl:if>
      </ranges>
    </xsl:if>
  </xsl:template>

  <xsl:template name="keep-range-families">
    <xsl:param as="xs:string*" name="keeping" select="()" tunnel="true"/>
    <xsl:copy>
      <xsl:apply-templates select="child::ranges[@gi = $keeping]" mode="keeping-range-families"/>
    </xsl:copy>
  </xsl:template>

  <xsl:mode name="keeping-range-families" on-no-match="shallow-copy"/>
  
  <xsl:template match="ranges" mode="keeping-range-families">
    <xsl:param as="xs:string*" name="keeping" select="()" tunnel="true"/>
    <xsl:variable name="still-overlapping" select="tokenize(@overlaps, '\s+')[. = $keeping]"/>
    <ranges gi="{ @gi }">
      <xsl:if test="$still-overlapping => exists()">
        <xsl:attribute name="overlaps" select="string-join($still-overlapping, ' ')"/>
      </xsl:if>
    </ranges>
  </xsl:template>
  
  <!-- Exposed for transparency and testability -->
  <xsl:function name="mnml:is-an-OHCO" as="xs:boolean">
    <xsl:param name="region" as="element(mnml:region)"/>
    <xsl:sequence select="empty($region//@overlaps/tokenize(., '\s+'))"/>
  </xsl:function>

  <!-- Returns a list of regions as XPath arrays -->
  <xsl:function name="mnml:find-hierarchies" as="array(*)*">
    <xsl:param name="region" as="element(mnml:region)"/>
    <xsl:variable name="found">
      <xsl:apply-templates select="$region" mode="finding-hierarchies"/>
    </xsl:variable>
    <xsl:iterate select="$found">
      <xsl:sequence select="array { ./ranges/@gi/string(.) }"/>
    </xsl:iterate>
  </xsl:function>

  <xsl:template name="find-hierarchies">
    <xsl:apply-templates select="descendant-or-self::region" mode="finding-hierarchies"/>
  </xsl:template>
  
  <xsl:mode name="finding-hierarchies" on-no-match="shallow-copy"/>
  
  <!-- Explodes to return zero or more regions for a region
       Result regions are all subregions, i.e. they have the same range types
       None of the result regions show any overlap -->
  <xsl:template match="region" mode="finding-hierarchies">
    <!-- We remove disruptors once at the top, thereafter passing this in -->
    <xsl:param name="checking" as="element(mnml:region)">
      <xsl:call-template name="remove-disruptors"/>
    </xsl:param>
    <xsl:choose>
      <!-- fail safe: if only disruptors were in the region nothing is returned -->
      <xsl:when test="empty($checking/ranges)"/>
      <!-- if only one range type is left, we return it -->
      <xsl:when test="empty($checking/descendant::ranges[2])">
        <xsl:sequence select="$checking"/>
      </xsl:when>
      <!-- if we like what we see, we return it -->
      <xsl:when test="$checking => mnml:is-an-OHCO()">
        <xsl:sequence select="$checking"/>
      </xsl:when>
      <!-- otherwise, we split out subgroups and check them -->
      <xsl:otherwise>
        <!-- combinations of all ranges given, minus one -->
        <xsl:for-each select="$checking/ranges[exists(@overlaps)]">
          <xsl:variable name="each-range-type" select="string(@gi)"/>
          <xsl:variable name="with-one-fewer" as="element()">
            <xsl:apply-templates select="$checking" mode="removing-range-families">
              <xsl:with-param name="removing" tunnel="true" select="$each-range-type"/>
            </xsl:apply-templates>
          </xsl:variable>
          <xsl:apply-templates select="$with-one-fewer" mode="finding-hierarchies">
            <xsl:with-param name="checking" select="$with-one-fewer" as="element()"/>
          </xsl:apply-templates>
        </xsl:for-each>
      </xsl:otherwise>
    </xsl:choose>
  </xsl:template>  


  <xsl:mode name="region-as-ohco"/>
  
  <!-- Gives defective results on unexpanded regions b/c not detecting potential alternatives: any overlaps cancel each other -->
  <xsl:template match="region" mode="region-as-ohco" as="element(mnml:ohco)">
    <ohco ranges="{ ranges[empty(@overlaps)]/@gi => string-join(' ') }"/>
  </xsl:template>
  
  <xsl:template match="*" mode="region-as-ohco"/>
  
  
    
</xsl:stylesheet>
