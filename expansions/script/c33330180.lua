--c33330180 通灵术
--速攻魔法
--这个卡名的卡1回合只能发动1次，在决斗中只能发动3次。
--①：从额外卡组把1只「通灵兽」怪兽特殊召唤。这个效果特殊召唤的怪兽在回合结束时送去墓地。
local s,id,o=GetID()
--系列判定键：与 c33330182.lua（通灵兽 熊猫）的脚本内置字段 s.setname 保持一致
--注：本卡自身不是「通灵兽」卡，故不在此设置 s.setname，仅在筛选函数中引用该键
local SPN="SpiritBeast"

function s.spfilter(c,e,tp)
	return c.setname==SPN and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.initial_effect(c)
	--发动
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	--e1:SetCountLimit(1,id)							--1回合1次
	e1:SetCountLimit(3,id,EFFECT_COUNT_CODE_DUEL)	--决斗中3次
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetLocationCountFromEx(tp,tp,nil,nil)>0
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end

function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.GetLocationCountFromEx(tp,tp,nil,nil)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if not tc then return end
	if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==0 then return end
	--这个效果特殊召唤的怪兽在回合结束时送去墓地
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetLabel(Duel.GetTurnCount())
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetCondition(s.tgcon)
	e1:SetOperation(s.tgop)
	tc:RegisterEffect(e1)
end

function s.tgcon(e)
	--只在本回合的结束阶段处理（回合已切换则不处理）
	return Duel.GetTurnCount()~=e:GetLabel()
end

function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT)
end
