













local animationsCount = 5;
local animations = {};









local frame, texture, animationGroup, alpha1, scale1, scale2, rotation2;
for i = 1, animationsCount do
  frame = CreateFrame("Frame");


  texture = frame:CreateTexture();
  texture:SetTexture([[Interface\Cooldown\star4]]);
  texture:SetAlpha(0);
  texture:SetAllPoints();
  texture:SetBlendMode("ADD");


  animationGroup = texture:CreateAnimationGroup();


  alpha1 = animationGroup:CreateAnimation("Alpha");
  alpha1:SetChange(1);
  alpha1:SetDuration(0);
  alpha1:SetOrder(1);


  scale1 = animationGroup:CreateAnimation("Scale");
  scale1:SetScale(1.5, 1.5);
  scale1:SetDuration(0);
  scale1:SetOrder(1);


  scale2 = animationGroup:CreateAnimation("Scale");
  scale2:SetScale(0, 0);
  scale2:SetDuration(0.2);
  scale2:SetOrder(2);


  rotation2 = animationGroup:CreateAnimation("Rotation");
  rotation2:SetDegrees(90);
  rotation2:SetDuration(0.2);
  rotation2:SetOrder(2);

  animations[i] = {frame = frame, animationGroup = animationGroup};
end






local animationNum = 1;
local function animate(button)
  if DamageLifeDB and DamageLifeDB.project and DamageLifeDB.project.reduceMotion then return true end

  if (not button:IsVisible()) then
    return true;
  end

  local animation = animations[animationNum];
  local frame = animation.frame;
  local animationGroup = animation.animationGroup;


  frame:SetFrameStrata(button:GetFrameStrata());
  frame:SetFrameLevel(button:GetFrameLevel() + 10);
  frame:SetAllPoints(button);


  animationGroup:Stop();
  animationGroup:Play();


  animationNum = (animationNum % animationsCount) + 1;

  return true;
end













SnowfallKeyPress = SnowfallKeyPress or {};
SnowfallKeyPress.animation = SnowfallKeyPress.animation or {};
SnowfallKeyPress.animation.handlers = SnowfallKeyPress.animation.handlers or {};





SnowfallKeyPress.animation.defaultHandler = animate;
