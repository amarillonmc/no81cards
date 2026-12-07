--破碎世界的愚者-光
local s,id=GetID()

function s.initial_effect(c)
	--连接召唤
	c:EnableReviveLimit()
	aux.AddLinkProcedure(c,s.matfilter,1,1)

	--①：这张卡连接召唤的场合才能发动。进行1只3星以下的「破碎世界」怪兽的召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.sumcon)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
end

--连接素材：「破碎世界的愚者」1只
function s.matfilter(c)
	return c:IsCode(6100146)
end

--连接召唤成功时
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end

--可以通常召唤的3星以下「破碎世界」怪兽
function s.sumfilter(c)
	return c:IsSetCard(0x616) and c:IsType(TYPE_MONSTER)
		and c:IsLevelBelow(3) and c:IsSummonable(true,nil)
end

function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsPlayerCanSummon(tp)
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			and Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end

function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)
	local g=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil)
	if #g>0 then
		--以效果进行通常召唤，不占用本回合的通常召唤次数
		Duel.Summon(tp,g:GetFirst(),true,nil)
	end
end
