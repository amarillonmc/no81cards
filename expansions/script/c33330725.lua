--残霞降影
--c33330725
local s,id,o=GetID()
function s.initial_effect(c)
	--自己场上没有怪兽存在的场合，这张卡的发动从手卡也能用
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e0:SetCondition(s.handcon)
	c:RegisterEffect(e0)
	--①：自己手卡·场上2只怪兽除外，从额外卡组把1只「残霞」怪兽特殊召唤。
	--    这个效果发动的回合，自己不能把除外的卡的效果发动
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.tg1)
	e1:SetOperation(s.op1)
	c:RegisterEffect(e1)
	--②：把墓地的这张卡除外才能发动。这个卡名以外自己被除外的1张「残霞」卡加入手卡
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,3))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+10000)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tg2)
	e2:SetOperation(s.op2)
	c:RegisterEffect(e2)
end
--手卡发动的条件：自己场上没有怪兽
function s.handcon(e)
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_MZONE,0)==0
end
--① 效果内除外的素材：自己手卡·场上2只怪兽（场上的需表侧，才能确认是怪兽）
function s.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
		and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
--① 额外卡组的「残霞」怪兽（不看怪兽区格数，判定阶段用）
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x555) and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
--① 效果处理后、除外素材腾出格子时用的过滤器
function s.spfilter2(c,e,tp)
	return s.spfilter(c,e,tp) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,2,nil)
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_HAND+LOCATION_MZONE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--这个效果发动的回合，自己不能把除外的卡的效果发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.acfilter)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	--效果内除外2只怪兽（不是cost）
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))
	local rg=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,nil):Select(tp,2,2,nil)
	if rg:GetCount()<2 then return end
	if Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)<=0 then return end
	Duel.BreakEffect()
	--先除外再看是否有可用区域
	if not Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp) then return end
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,2))
	local tc=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp):GetFirst()
	if tc then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
function s.acfilter(e,re,tp)
	return re:GetHandler():IsLocation(LOCATION_REMOVED)
end
--②：自己表侧除外的「残霞」卡（这张卡自身卡名以外）
function s.thfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x555) and c:IsLocation(LOCATION_REMOVED)
		and not c:IsCode(id) and c:IsAbleToHand()
end
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,4))
	local tc=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_REMOVED,0,1,1,nil):GetFirst()
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
		--加入手卡后给对方确认
		Duel.ConfirmCards(1-tp,tc)
	end
end
