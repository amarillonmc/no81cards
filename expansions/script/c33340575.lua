local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	aux.AddCodeList(c,33344455)
	aux.EnableChangeCode(c,33340530,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)

	-- 注册自肃计数器：只要是从额外卡组特召的，就必须是魔法师族
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)

	-- ②：展示并送墓作为Cost，赋予抗性
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) 
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.procost)
	e2:SetOperation(s.proop)
	c:RegisterEffect(e2)

	-- ③：作为Cost送墓时触发（必发效果），里侧除外自身
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F) 
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,id+1) 
	e3:SetCondition(s.rmcon)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)	
	s.alice_effect=e3
end

-- ==========================================
-- 自肃相关函数
-- ==========================================
function s.counterfilter(c)
	-- 记录特召行为：不从额外卡组特召，或者从额外卡组特召的是魔法师族
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsRace(RACE_SPELLCASTER)
end
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 发动后的限制：不能特召在额外卡组且不是魔法师族的怪兽
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_SPELLCASTER)
end

-- ==========================================
-- ②的效果逻辑：展示手卡，从卡组送墓，赋予抗性
-- ==========================================
function s.cfilter(c)
	return c:IsCode(33344455) and c:IsAbleToGraveAsCost()
end
function s.procost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsPublic() 
		and Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 -- 检查此回合发动前是否违反过自肃
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_DECK,0,1,nil) end

	-- 添加发动的后续自肃
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
	Duel.ConfirmCards(1-tp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_DECK,0,1,1,nil)
	Duel.SendtoGrave(g,REASON_COST)
end
function s.proop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.protg)
	e1:SetValue(s.proval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	Duel.RegisterEffect(e1,tp)
end
function s.protg(e,c)
	return c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_RITUAL)
end
function s.proval(e,re,rp)
	local rc=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and not rc:IsRace(RACE_SPELLCASTER)
end

-- ==========================================
-- ③的效果逻辑：作为Cost送墓，里侧除外
-- ==========================================
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsReason(REASON_COST) or not re or not re:IsActivated() then return false end
	
	local rc=re:GetHandler()
	return (re:IsActiveType(TYPE_MONSTER) and rc:IsRace(RACE_SPELLCASTER)) or re:IsActiveType(TYPE_SPELL)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		Duel.Remove(c,POS_FACEDOWN,REASON_EFFECT)
	end
end