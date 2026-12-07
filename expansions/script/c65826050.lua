--蓝色肥鱼的漆黑
--①：在自己场上把1只「暗黑球衍生物」特殊召唤或表侧表示放置。（那衍生物的效果由它自己的脚本持有）
--②：「暗黑球衍生物」从自己场上离开的场合才能发动。把墓地的这张卡在自己魔陷区盖放。
local s,id,o=GetID()
local TOKEN=65826015
local SETCODE=43570
function s.initial_effect(c)
	--卡名记述：卡面文本写了这些卡名，供「扩容」等效果用 aux.IsCodeListed 检索
	aux.AddCodeList(c,65826015)
	--① 发动：特殊召唤或表侧放置「暗黑球衍生物」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--② 「暗黑球衍生物」从自己场上离开：把墓地的这张卡盖放
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCountLimit(1,id+o)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.retcon)
	e2:SetTarget(s.rettg)
	e2:SetOperation(s.retop)
	c:RegisterEffect(e2)
end
--自己空着的主要怪兽区数量、魔法与陷阱区域数量
function s.zonecount(tp)
	return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD),
		Duel.GetLocationCount(tp,LOCATION_SZONE,tp,LOCATION_REASON_TOFIELD)
end
--禁止掩码：自己场上已经有卡的区域 + EX区(bit5/6) + 场地(bit13)，SelectField 里这些都不可选
function s.forbidmask(tp,location)
	local forbid=location==LOCATION_MZONE and 0x3fe0 or 0x201f
	for tc in aux.Next(Duel.GetMatchingGroup(nil,tp,location,0,nil)) do
		local seq=tc:GetSequence()
		if location==LOCATION_MZONE then
			forbid=forbid|(1<<seq)
		else
			forbid=forbid|(1<<(8+seq))
		end
	end
	return forbid
end
function s.cansp(tp,mz)
	return mz>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN,SETCODE,0x4021,2000,0,1,RACE_THUNDER,ATTRIBUTE_EARTH,POS_FACEUP)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local mz,sz=s.zonecount(tp)
	local cansp=s.cansp(tp,mz)
	if chk==0 then return cansp or sz~=0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local mz,sz=s.zonecount(tp)
	if not s.cansp(tp,mz) then mz=0 end
	if mz==0 and sz==0 then return end
	--先让玩家选「特殊召唤」还是「当作永续魔法卡表侧表示放置」，再只给该类型里空着的区域：
	--这样既不会把衍生物塞进 EX 区/场地，也不会选到已经有卡的位置（Duel.SelectField 的 filter 是禁止掩码）
	local mode
	if mz>0 and sz>0 then
		mode=Duel.SelectOption(tp,aux.Stringid(id,3),aux.Stringid(id,4))
	elseif mz>0 then
		mode=0
	else
		mode=1
	end
	local zone=0
	if mode==0 then
		zone=Duel.SelectField(tp,1,LOCATION_MZONE,0,s.forbidmask(tp,LOCATION_MZONE),TOKEN)
	else
		zone=Duel.SelectField(tp,1,LOCATION_SZONE,0,s.forbidmask(tp,LOCATION_SZONE),TOKEN)
	end
	if zone==0 then return end
	local token=Duel.CreateToken(tp,TOKEN)
	if not token then return end
	if zone&0x7f~=0 then
		local seq=0
		for i=0,4 do
			if (zone>>i)&1==1 then seq=i break end
		end
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP,0x1<<seq)
		Duel.SpecialSummonComplete()
	else
		local seq=0
		for i=0,4 do
			if (zone>>(8+i))&1==1 then seq=i break end
		end
		--魔陷区放置的场合当作永续魔法卡表侧表示（官方写法：MoveToField 后挂 EFFECT_CHANGE_TYPE）
		if Duel.MoveToField(token,tp,tp,LOCATION_SZONE,POS_FACEUP,true,0x1<<seq) then
			local et=Effect.CreateEffect(token)
			et:SetCode(EFFECT_CHANGE_TYPE)
			et:SetType(EFFECT_TYPE_SINGLE)
			et:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			et:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			et:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			token:RegisterEffect(et)
		end
	end
	--①「那之后」：给自己场上的「暗黑球衍生物」全部放置1个暗黑球指示物
	s.addcounters(tp)
end
--给自己场上的「暗黑球衍生物」全部放置1个暗黑球指示物
function s.addcounters(tp)
	local g=Duel.GetMatchingGroup(function(c) return c:IsCode(TOKEN) and c:GetControler()==tp end,tp,LOCATION_ONFIELD,0,nil)
	for tc in aux.Next(g) do tc:AddCounter(0xa32,1) end
end
function s.retfilter(c,tp)
	return c:IsCode(TOKEN) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:GetPreviousControler()==tp
end
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.retfilter,1,nil,tp) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
end
function s.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable() end
	Duel.SetOperationInfo(0,CATEGORY_SSET,e:GetHandler(),1,0,0)
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsLocation(LOCATION_SZONE) then return end
	Duel.SSet(tp,c)
end
