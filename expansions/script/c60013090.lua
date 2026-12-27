-- 露西亚·逆冕
local cm,m,o=GetID()

local F_POSC=m+30000000		-- ②的抗性已适用，等待变更表示状态（卡片flag）
local F_TH=m+40000000		-- ③的检索：每回合1次（玩家flag）

cm.isPN=true				-- 规则上当作「升格者」卡使用

-- 语音：登场用 str7，战斗用 str8~str15
function cm.entryvoice()
	Duel.Hint(24,0,aux.Stringid(60013085,6))
end
function cm.battlevoice()
	Duel.Hint(24,0,aux.Stringid(60013085,math.random(7,14)))
end

function cm.initial_effect(c)
	aux.AddCodeList(c,60013085)
	c:EnableReviveLimit()

	-- 不能通常召唤，也不能用其他方式特殊召唤
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetValue(aux.FALSE)
	c:RegisterEffect(e0)

	-- 效果外特招只能表侧攻击表示，不能表侧守备表示
	local ep=Effect.CreateEffect(c)
	ep:SetType(EFFECT_TYPE_FIELD)
	ep:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	ep:SetCode(EFFECT_LIMIT_SPECIAL_SUMMON_POSITION)
	ep:SetRange(LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK+LOCATION_EXTRA+LOCATION_REMOVED+LOCATION_MZONE)
	ep:SetTargetRange(1,1)
	ep:SetTarget(cm.splimitpos)
	c:RegisterEffect(ep)

	-- 手卡：持续公开中且自己场上没有卡时必须特殊召唤（无次数限制）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(m,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_ADJUST)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(cm.hspcon)
	e1:SetTarget(cm.hsptg)
	e1:SetOperation(cm.hspop)
	c:RegisterEffect(e1)

	-- 墓地：自己场上没有卡时必须特殊召唤（无次数限制）
	local e2=e1:Clone()
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(cm.gyspcon)
	e2:SetOperation(cm.gyspop)
	c:RegisterEffect(e2)

	-- ①：对方把魔法·陷阱卡发动时才能发动（拦截魔法·陷阱卡效果的连锁）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(m,2))
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_HAND)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetCondition(cm.damcon)
	e4:SetTarget(cm.damtg)
	e4:SetOperation(cm.damop)
	c:RegisterEffect(e4)

	-- ②：攻击表示时不会被战斗破坏（仿露西亚·深红囚影的表示状态抗性）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(cm.indescon)
	e5:SetValue(cm.indesval)
	c:RegisterEffect(e5)

	-- ②：守备表示时不受其他卡发动的效果影响
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_IMMUNE_EFFECT)
	e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetCondition(cm.immcon)
	e6:SetValue(cm.immval)
	c:RegisterEffect(e6)

	-- ②：抗性适用后，立即变成另一种表示状态
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e7:SetCode(EVENT_ADJUST)
	e7:SetRange(LOCATION_MZONE)
	e7:SetOperation(cm.posop)
	c:RegisterEffect(e7)

	-- ③：对方把怪兽召唤·特殊召唤成功时必发（无次数限制，拦截怪兽效果的连锁）
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(m,4))
	e8:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_GRAVE_ACTION+CATEGORY_LEAVE_GRAVE)
	e8:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e8:SetCode(EVENT_SUMMON_SUCCESS)
	e8:SetProperty(EFFECT_FLAG_DELAY)
	e8:SetRange(LOCATION_MZONE)
	e8:SetCondition(cm.thcon)
	e8:SetTarget(cm.thtg)
	e8:SetOperation(cm.thop)
	c:RegisterEffect(e8)
	local e9=e8:Clone()
	e9:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e9)
end

-- 效果外特招禁止守备表示（表侧/里侧守备），只允许表侧攻击
function cm.splimitpos(e,c,sump,sumtype,sumpos,targetp)
	return c==e:GetHandler() and bit.band(sumpos,POS_DEFENSE)>0
end

-- 场上没有卡（含场地、灵摆区）
function cm.emptyfield(tp)
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD+LOCATION_FZONE+LOCATION_PZONE,0)==0
end

-- 手卡特殊召唤
function cm.hspcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPublic() and cm.emptyfield(tp)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,true,POS_FACEUP_ATTACK)
end
function cm.hsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function cm.hspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.SpecialSummon(c,0,tp,tp,true,true,POS_FACEUP_ATTACK)==0 then return end
	c:CompleteProcedure()
	cm.entryvoice()
	cm.battlevoice()
end

-- 墓地特殊召唤
function cm.gyspcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return cm.emptyfield(tp)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,true,POS_FACEUP_ATTACK)
end
function cm.gyspop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if Duel.SpecialSummon(c,0,tp,tp,true,true,POS_FACEUP_ATTACK)==0 then return end
	-- 参考「秘旋谍」的离场除外：用 EFFECT_LEAVE_FIELD_REDIRECT 直接改写离场去向
	local re=Effect.CreateEffect(c)
	re:SetType(EFFECT_TYPE_SINGLE)
	re:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	re:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
	re:SetValue(LOCATION_DECKSHF)
	re:SetReset(RESET_EVENT+RESETS_REDIRECT)
	c:RegisterEffect(re,true)
	c:CompleteProcedure()
	cm.entryvoice()
	cm.battlevoice()
end

-- ①
function cm.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 需要自己（这张卡）未公开才能发动
	return not e:GetHandler():IsPublic() and rp==1-tp and re and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
end
function cm.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,800)
	Duel.SetChainLimit(cm.chlimST)
end
function cm.chlimST(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsType(TYPE_SPELL+TYPE_TRAP))
end
function cm.damop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsLocation(LOCATION_HAND) then
		Duel.ConfirmCards(1-tp,c)
		local pe=Effect.CreateEffect(c)
		pe:SetType(EFFECT_TYPE_SINGLE)
		pe:SetCode(EFFECT_PUBLIC)
		pe:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		pe:SetDescription(aux.Stringid(m,3))
		pe:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(pe)
	end
	Duel.Damage(tp,800,REASON_EFFECT)
	cm.battlevoice()
end

-- ②
function cm.indescon(e)
	return e:GetHandler():IsPosition(POS_FACEUP_ATTACK)
end
function cm.indesval(e,c)
	Card.RegisterFlagEffect(e:GetHandler(),F_POSC,0,0,1)
	return true
end
function cm.immcon(e)
	return e:GetHandler():IsPosition(POS_FACEUP_DEFENSE)
end
function cm.immval(e,te_or_c)
	local res=aux.GetValueType(te_or_c)~="Effect"
		or (te_or_c:IsActivated() and te_or_c:GetOwner()~=e:GetHandler())
	if res then Card.RegisterFlagEffect(e:GetHandler(),F_POSC,0,0,1) end
	return res
end
function cm.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(F_POSC)==0 or not c:IsCanChangePosition() then return end
	local pos=c:IsPosition(POS_FACEUP_ATTACK) and POS_FACEUP_DEFENSE or POS_FACEUP_ATTACK
	if Duel.ChangePosition(c,pos)~=0 then
		Card.ResetFlagEffect(c,F_POSC)
		cm.battlevoice()
	end
end

-- ③
function cm.thcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp
end
function cm.thfilter(c)
	return aux.IsCodeListed(c,60013085) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
function cm.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if Duel.GetFlagEffect(tp,F_TH)==0
		and Duel.IsExistingMatchingCard(cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	end
	Duel.SetChainLimit(cm.chlimMON)
end
function cm.chlimMON(te,rp,tp)
	local tc=te:GetHandler()
	return not (tc and tc:IsType(TYPE_MONSTER))
end
function cm.thop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,F_TH)>0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,cm.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()==0 then return end
	Duel.RegisterFlagEffect(tp,F_TH,RESET_PHASE+PHASE_END,0,1)
	Duel.SendtoHand(g,nil,REASON_EFFECT)
	Duel.ConfirmCards(1-tp,g)
	cm.battlevoice()
end
