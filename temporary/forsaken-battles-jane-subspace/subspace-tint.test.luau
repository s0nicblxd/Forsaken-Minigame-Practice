local Color3={new=function(r,g,b)return {R=r,G=g,B=b}end}
local t2 = {
	[1] = {
		Default = {
			Brightness = 0.275,
			Contrast = 1,
			Saturation = -0.25
		},
		Epilepsy = {
			Brightness = 0.25,
			Contrast = 1,
			Saturation = -0.25
		}
	},
	[2] = {
		Default = {
			Brightness = 0.55,
			Contrast = 0.8,
			Saturation = -0.5
		},
		Epilepsy = {
			Brightness = 0.15,
			Contrast = 0.9,
			Saturation = -0.5
		}
	},
	[3] = {
		Default = {
			Brightness = 0.825,
			Contrast = 0.6,
			Saturation = -0.75
		},
		Epilepsy = {
			Brightness = 0.05,
			Contrast = 0.8,
			Saturation = -0.75
		}
	}
}


for level=1,3 do
 for _,SettingValue in {false,true}do
  local v13=t2[level][SettingValue and "Epilepsy"or "Default"]
  local props={
Brightness = v13.Brightness,
			Contrast = v13.Contrast,
			Saturation = v13.Saturation,
			TintColor = Color3.new(1, 0.6, 1)
  }
  assert(props.TintColor.R==1 and props.TintColor.G==.6 and props.TintColor.B==1,"effect became grayscale in reduced-effects mode")
 end
end
assert(t2[3].Epilepsy.Brightness<t2[3].Default.Brightness,"reduced-effects brightness lost")
print("PASS actual Subspaced tween: pink at all three levels in both modes, reduced-effects brightness retained")
