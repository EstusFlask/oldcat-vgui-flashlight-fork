"Resource/UI/dropdownWeatherControl.res"
{
	"PnlBackground"
	{
		"ControlName"			"Panel"
		"fieldName"				"PnlBackground"
		"xpos"					"0"
		"ypos"					"0"
		"zpos"					"-1"
		"wide"					"190"
		"tall"					"100"
		"visible"				"1"
		"enabled"				"1"
		"paintbackground"		"1"
		"paintborder"			"1"
	}
	"Background1"
	{
		"ControlName"		"EditablePanel"
		"fieldName"			"Background1"
		"xpos"					"0"
		"ypos"					"0"
		"zpos"					"0"
		"wide"					"190"
		"tall"					"100"
		"visible"				"1"
		"enabled"				"1"
		"bgcolor_override"	"0 0 0 255"
		"PaintBackgroundType"	"1"
	}
	"Rain"
	{
		"ControlName"		"Label"
		"fieldName"		"Rain"
		"xpos"			"10"
		"ypos"			"2"//themlabelsypos
		"wide"			"55"
		"tall"			"12"
		"autoResize"	"0"
		"pinCorner"		"0"
		"visible"		"1"
		"enabled"		"1"
		"textAlignment"			"east"
		"Font"					"defaultverysmall"
		"tabPosition"	"0"
		"labelText"				"雨"
		"fgcolor_override"		"139 139 139 255"//desc_color
		//"bgcolor_override"		"0 0 255 200"
		"zpos"					"1"
	}
	"RainParticleDensity"
	{
		"ControlName"			"SliderControl"
		"fieldName"				"RainParticleDensity"
		"xpos"					"60"//sliderxpos
		"ypos"					"2"
		"zpos"					"5"
		"wide"					"90"//sliderwidth
		"tall"					"6"
		"visible"				"1"
		"enabled"				"1"
		"tabRate"				"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"conCommand"			"r_RainParticleDensity"
		"inverseFill"			"0"
		"navUp"				"fogoverride"
		"navDown"			"SnowParticles"
		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"visible"				"1"
			"enabled"				"1"
			"labeltext"				" "
			"style"					"smallbutton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
			"usablePlayerIndex"		"nobody"
		}
	}
	"Snow"
	{
		"ControlName"		"Label"
		"fieldName"		"Snow"
		"xpos"			"10"
		"ypos"			"22"//themlabelsypos
		"wide"			"55"
		"tall"			"12"
		"autoResize"	"0"
		"pinCorner"		"0"
		"visible"		"1"
		"enabled"		"1"
		"textAlignment"			"east"
		"Font"					"defaultverysmall"
		"tabPosition"	"0"
		"labelText"				"雪"
		"fgcolor_override"		"139 139 139 255"//desc_color
		//"bgcolor_override"		"0 0 255 200"
		"zpos"					"1"
	}
	"SnowParticles"
	{
		"ControlName"			"SliderControl"
		"fieldName"				"SnowParticles"
		"xpos"					"60"//sliderxpos
		"ypos"					"22"
		"zpos"					"5"
		"wide"					"90"//sliderwidth
		"tall"					"6"
		"visible"				"1"
		"enabled"				"1"
		"tabRate"				"0"
		"minValue"				"0"
		"maxValue"				"800"
		"stepSize"				"1"
		"conCommand"			"r_SnowParticles"
		"inverseFill"			"0"
		"navUp"				"RainParticleDensity"
		"navDown"			"fogoverride"
		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"visible"				"1"
			"enabled"				"1"
			"labeltext"				" "
			"style"					"smallbutton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
			"usablePlayerIndex"		"nobody"
		}
	}
	"Fog"
	{
		"ControlName"		"Label"
		"fieldName"		"Fog"
		"xpos"			"10"
		"ypos"			"42"//themlabelsypos
		"wide"			"55"
		"tall"			"12"
		"autoResize"	"0"
		"pinCorner"		"0"
		"visible"		"1"
		"enabled"		"1"
		"textAlignment"			"east"
		"Font"					"defaultverysmall"
		"tabPosition"	"0"
		"labelText"				"雾"
		"fgcolor_override"		"139 139 139 255"//desc_color
		//"bgcolor_override"		"0 0 255 200"
		"zpos"					"1"
	}
	"fogoverride"
	{
		"ControlName"			"SliderControl"
		"fieldName"				"fogoverride"
		"xpos"					"60"//sliderxpos
		"ypos"					"42"
		"zpos"					"5"
		"wide"					"90"//sliderwidth
		"tall"					"6"
		"visible"				"1"
		"enabled"				"1"
		"tabRate"				"0"
		"minValue"				"0"
		"maxValue"				"1"
		"stepSize"				"1"
		"conCommand"			"fog_override"
		"inverseFill"			"0"
		"navUp"				"SnowParticles"
		"navDown"			"RainParticleDensity"
		//button and label
		"BtnDropButton"
		{
			"ControlName"			"L4D360HybridButton"
			"fieldName"				"BtnDropButton"
			"visible"				"1"
			"enabled"				"1"
			"labeltext"				" "
			"style"					"smallbutton"
			"ActivationType"		"1"
			"OnlyActiveUser"		"1"
			"usablePlayerIndex"		"nobody"
		}
	}
}