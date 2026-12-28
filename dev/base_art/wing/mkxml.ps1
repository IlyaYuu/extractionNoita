# Writes hide_decor.xml and hide_mouse.xml from the wing picture (lantern tops follow the ceiling).
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$m = [Drawing.Bitmap]::new("$PSScriptRoot/wing.png")
function Get-Top($x) { for ($y = 56; $y -lt 216; $y++) { $c = $m.GetPixel($x,$y); if ($c.A -eq 255 -and $c.R -eq 0 -and $c.G -eq 0 -and $c.B -eq 0x42) { return $y } } }
$f = 'mods/extraction/files'
function Get-Ember { @'
    <ParticleEmitterComponent
      emitted_material_name="spark_yellow"
      create_real_particles="0"
      emit_cosmetic_particles="1"
      render_on_grid="1"
      fade_based_on_lifetime="1"
      collide_with_grid="1"
      render_back="0"
      gravity.x="0"
      gravity.y="0"
      count_min="1"
      count_max="1"
      is_emitting="1"
      offset.x="3"
      offset.y="0"
      x_pos_offset_min="-4"
      x_pos_offset_max="4"
      y_pos_offset_min="-2"
      y_pos_offset_max="2"
      x_vel_min="-5"
      x_vel_max="5"
      y_vel_min="-12"
      y_vel_max="-4"
      lifetime_min="0.5"
      lifetime_max="1.2"
      airflow_force="0.3"
      airflow_time="0.3"
      airflow_scale="0.1"
      emission_interval_min_frames="50"
      emission_interval_max_frames="110"
      emission_chance="30" >
    </ParticleEmitterComponent>
'@ }
function Get-Flame($x, $y, $anim, $radius) { @"
  <Entity>
    <InheritTransformComponent>
      <Transform position.x="$x" position.y="$y" ></Transform>
    </InheritTransformComponent>
    <SpriteComponent image_file="$f/base_lantern_flame.xml" offset_x="0" offset_y="0" rect_animation="$anim" z_index="1.4" emissive="1" >
    </SpriteComponent>
    <LightComponent radius="$radius" r="255" g="170" b="90" offset_x="3" offset_y="4" >
    </LightComponent>
$(Get-Ember)
  </Entity>

"@ }
$sprites = ''; $flames = ''
$lx = 124,190,256,322,388; $fdy = 58,55,60,56,59; $an = 'a','b','c','a','b'
for ($k = 0; $k -lt 5; $k++) {
  $top = (Get-Top $lx[$k]) - 2
  $sprites += "  <SpriteComponent image_file=`"$f/base_lantern_$($k+1).png`" offset_x=`"$(256-($lx[$k]-5))`" offset_y=`"$(216-$top)`" z_index=`"1.5`" >`n  </SpriteComponent>`n`n"
  $flames += Get-Flame ($lx[$k]-3-256) ($top+$fdy[$k]-216) $an[$k] 72
}
$sprites += "  <SpriteComponent image_file=`"$f/hide_lamp.png`" offset_x=`"-220`" offset_y=`"40`" z_index=`"1.5`" >`n  </SpriteComponent>`n`n"
$flames += Get-Flame 221 -35 'c' 56
$m.Dispose()
$xml = @"
<Entity name="ex_hide_decor" tags="ex_hide,ex_hide_decor" >

$sprites$flames  <Entity>
    <InheritTransformComponent>
      <Transform position.x="-122" position.y="-10" ></Transform>
    </InheritTransformComponent>
    <SpriteComponent image_file="$f/hide_mouse.xml" offset_x="0" offset_y="0" rect_animation="wait" z_index="1.4" emissive="0" >
    </SpriteComponent>
  </Entity>

  <Entity>
    <InheritTransformComponent>
      <Transform position.x="0" position.y="-86" ></Transform>
    </InheritTransformComponent>
    <ParticleEmitterComponent
      emitted_material_name="spark_white"
      create_real_particles="0"
      emit_cosmetic_particles="1"
      render_on_grid="1"
      fade_based_on_lifetime="1"
      collide_with_grid="1"
      render_back="0"
      gravity.x="0"
      gravity.y="0"
      count_min="1"
      count_max="1"
      is_emitting="1"
      color="ff807868"
      x_pos_offset_min="-185"
      x_pos_offset_max="185"
      y_pos_offset_min="-35"
      y_pos_offset_max="65"
      x_vel_min="-4"
      x_vel_max="4"
      y_vel_min="-2"
      y_vel_max="3"
      lifetime_min="4"
      lifetime_max="8"
      airflow_force="0.2"
      airflow_time="1"
      airflow_scale="0.05"
      emission_interval_min_frames="50"
      emission_interval_max_frames="100" >
    </ParticleEmitterComponent>
  </Entity>

</Entity>
"@
[IO.File]::WriteAllText("$PSScriptRoot/hide_decor.xml", $xml)
$mouse = @"
<Sprite filename="$f/hide_mouse.png" offset_x="0" offset_y="0" default_animation="wait" >
 <RectAnimation name="wait" pos_x="0" pos_y="0" frame_count="1" frame_width="16" frame_height="10" frame_wait="4.5" frames_per_row="1" loop="0" next_animation="peek" >
 </RectAnimation>
 <RectAnimation name="peek" pos_x="16" pos_y="0" frame_count="1" frame_width="16" frame_height="10" frame_wait="1.2" frames_per_row="1" loop="0" next_animation="sniff" >
 </RectAnimation>
 <RectAnimation name="sniff" pos_x="32" pos_y="0" frame_count="2" frame_width="16" frame_height="10" frame_wait="0.45" frames_per_row="2" loop="0" next_animation="hide" >
 </RectAnimation>
 <RectAnimation name="hide" pos_x="16" pos_y="0" frame_count="1" frame_width="16" frame_height="10" frame_wait="0.6" frames_per_row="1" loop="0" next_animation="wait" >
 </RectAnimation>
</Sprite>
"@
[IO.File]::WriteAllText("$PSScriptRoot/hide_mouse.xml", $mouse)
