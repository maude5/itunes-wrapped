<?xml version="1.0" encoding="UTF-8"?>

<xsl:stylesheet version="1.0"
xmlns:xsl="http://www.w3.org/1999/XSL/Transform"> 

<xsl:template match="/">
	<library>
		<tunes>
	<xsl:for-each select="plist/dict/dict/dict">
	<item>
	  <prst_id><xsl:value-of select="key[.='Persistent ID']/following-sibling::string"/></prst_id>
		<id><xsl:value-of select="key[.='Track ID']/following-sibling::integer"/></id>
		<title><xsl:value-of select="key[.='Name']/following-sibling::string"/></title>
		<artist><xsl:value-of select="key[.='Artist']/following-sibling::string"/></artist>
		<album><xsl:value-of select="key[.='Album']/following-sibling::string"/></album>
		<album_artist><xsl:value-of select="key[.='Album Artist']/following-sibling::string"/></album_artist>
		<length><xsl:value-of select="key[.='Total Time']/following-sibling::integer"/></length>
		<year><xsl:value-of select="key[.='Year']/following-sibling::integer"/></year>
		<added><xsl:value-of select="key[.='Date Added']/following-sibling::date"/></added>
		<bitrate><xsl:value-of select="key[.='Bit Rate']/following-sibling::integer"/></bitrate>
		<playcount><xsl:value-of select="key[.='Play Count']/following-sibling::integer"/></playcount>
		<lastplay><xsl:value-of select="key[.='Play Date UTC']/following-sibling::date"/></lastplay>
		</item>
	</xsl:for-each>
	</tunes>
<playlists>
	<xsl:for-each select="plist/dict/array/dict">
	<item>
		<title><xsl:value-of select="key[.='Name']/following-sibling::string"/></title>
		<id><xsl:value-of select="key[.='Playlist ID']/following-sibling::integer"/></id>
		<elements>
		<xsl:for-each select="array/dict">
			<track_id><xsl:value-of select="key[.='Track ID']/following-sibling::integer"/></track_id>
		</xsl:for-each>
		</elements>
	</item>
	</xsl:for-each>
	</playlists>
	</library>
</xsl:template>

</xsl:stylesheet>