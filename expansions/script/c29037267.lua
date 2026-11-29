--慈悲的魔王·特蕾西娅
local cm,m=GetID()
function cm.initial_effect(c)
	aux.AddCodeList(c,29014311)
	--①：把自己的手卡·场上的1只其他的恶魔族怪兽解放，这张卡从手卡特殊召唤
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(cm.spcon)
	e1:SetTarget(cm.sptg)
	e1:SetOperation(cm.spop)
	c:RegisterEffect(e1)
	--②：自己·对方回合，把「无根之人的故国」在自己场地区域表侧表示放置，或者把1只恶魔族「方舟骑士团」怪兽加入手卡或特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(m,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetCountLimit(1,m)
	e2:SetTarget(cm.fstg)
	e2:SetOperation(cm.fsop)
	c:RegisterEffect(e2)
end
--「方舟骑士团」卡
function cm.arknight(c)
	return c:IsSetCard(0x87af) or (_G["c"..c:GetCode()] and _G["c"..c:GetCode()].named_with_Arknight)
end
--「无根之人的故国」
function cm.fscard(c)
	return c:IsCode(29014311)
end
function cm.envfilter(c)
	return c:IsCode(29014311)
end
--恶魔族「方舟骑士团」怪兽
function cm.affilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and cm.arknight(c) and not c:IsCode(m)
end
--①
function cm.releasefilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_FIEND) and c~=e:GetHandler()
		and Duel.GetMZoneCount(tp,c)>0
end
function cm.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.CheckReleaseGroupEx(tp,cm.releasefilter,1,REASON_SPSUMMON,true,nil,e,tp)
end
function cm.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Duel.GetReleaseGroup(tp,true,REASON_SPSUMMON):Filter(cm.releasefilter,nil,e,tp)
	if g:GetCount()==0 then return false end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
	local rg=g:Select(tp,1,1,nil)
	if rg:GetCount()==0 then return false end
	rg:KeepAlive()
	e:SetLabelObject(rg)
	return true
end
function cm.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local rg=e:GetLabelObject()
	if not rg then return end
	Duel.Release(rg,REASON_SPSUMMON)
	rg:DeleteGroup()
end
--②
function cm.fstg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(cm.fscard,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(cm.envfilter,tp,LOCATION_FZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(cm.fsmonster,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function cm.fsmonster(c,e,tp)
	if not cm.affilter(c) then return false end
	if c:IsAbleToHand() then return true end
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
--把「无根之人的故国」在自己场地区域表侧表示放置（已有场地魔法时把它送去墓地）
function cm.placefield(tp)
	local g=Duel.GetMatchingGroup(cm.fscard,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
	if fc then
		Duel.SendtoGrave(fc,REASON_RULE)
		Duel.BreakEffect()
	end
	Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
end
function cm.fsop(e,tp,eg,ep,ev,re,r,rp)
	--处理时再判断两种做法是否可行
	local b1=Duel.IsExistingMatchingCard(cm.fscard,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(cm.envfilter,tp,LOCATION_FZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(cm.fsmonster,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	if not (b1 or b2) then return end
	--两种做法都可行时，在这里询问是否作为代替
	local usealt=0
	if b2 and (not b1 or Duel.SelectYesNo(tp,e:GetDescription())) then
		usealt=1
	end
	if usealt==0 then
		--放置「无根之人的故国」
		cm.placefield(tp)
		return
	end
	--作为代替：把1只恶魔族「方舟骑士团」怪兽加入手卡或特殊召唤
	local g=Duel.GetMatchingGroup(cm.fsmonster,tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if not tc then return end
	local b1=tc:IsAbleToHand()
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
	if b2 and (not b1 or Duel.SelectOption(tp,1190,1152)==1) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	elseif b1 then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	end
end
