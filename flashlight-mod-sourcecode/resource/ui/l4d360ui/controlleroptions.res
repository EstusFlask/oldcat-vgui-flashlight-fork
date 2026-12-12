"Resource/UI/ControllerOptions.res"
{
	"ControllerOptions"
	{
		"ControlName" "Frame"
		"fieldName" "ControllerOptions"
		"xpos" "0"
		"ypos" "0"
		"wide" "f0"
		// Extend the window so its native controller heading sits above the viewport.
		"tall" "f-32"
		"visible" "1"
		"enabled" "1"
	}
	"FlashlightDefaultsLabel"
	{
		"ControlName" "Label"
		"fieldName" "FlashlightDefaultsLabel"
		"xpos" "0"
		"ypos" "c75"
		"wide" "f0"
		"textAlignment" "center"
		"tall" "25"
		"visible" "1"
		"labelText" "已恢复原模组手电筒默认值 · 按 Esc 返回"
	}

	// Each pair caps the current value and then raises it to the original mod default.
	// Keep these values in sync with the defaults in oldcat_flashlight_settings.nut.
	"OldcatDefaultCeiling0"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultCeiling0"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "0"
		"maxValue" "0.25"
		"stepSize" "0.01"
		"conCommand" "r_flashlightconstant"
	}
	"OldcatDefaultFloor0"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultFloor0"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "0.25"
		"maxValue" "1"
		"stepSize" "0.01"
		"conCommand" "r_flashlightconstant"
	}
	"OldcatDefaultCeiling1"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultCeiling1"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "-0.01"
		"maxValue" "0"
		"stepSize" "0.01"
		"conCommand" "cl_max_shadow_renderable_dist"
	}
	"OldcatDefaultFloor1"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultFloor1"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "0"
		"maxValue" "3000"
		"stepSize" "0.01"
		"conCommand" "cl_max_shadow_renderable_dist"
	}
	"OldcatDefaultCeiling2"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultCeiling2"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "1"
		"maxValue" "100"
		"stepSize" "0.01"
		"conCommand" "r_flashlightfov"
	}
	"OldcatDefaultFloor2"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultFloor2"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "100"
		"maxValue" "179"
		"stepSize" "0.01"
		"conCommand" "r_flashlightfov"
	}
	"OldcatDefaultCeiling3"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultCeiling3"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "750"
		"maxValue" "950"
		"stepSize" "0.01"
		"conCommand" "r_flashlightfar"
	}
	"OldcatDefaultFloor3"
	{
		"ControlName" "SliderControl"
		"fieldName" "OldcatDefaultFloor3"
		"visible" "0"
		"enabled" "0"
		"wide" "1"
		"tall" "1"
		"minValue" "950"
		"maxValue" "3000"
		"stepSize" "0.01"
		"conCommand" "r_flashlightfar"
	}
}
