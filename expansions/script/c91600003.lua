-- 历练纯爱妖精·博学妖精
function c91600003.initial_effect(c)
    -- 超量召唤
    aux.AddXyzProcedure(c,nil,7,2,c91600003.ovfilter,aux.Stringid(91600003,0))
    c:EnableReviveLimit()
    -- 取除素材检索魔法
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(91600003,1))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetCost(c91600003.cost1)
    e1:SetTarget(c91600003.tg1)
    e1:SetOperation(c91600003.op1)
    c:RegisterEffect(e1)
    -- 手卡叠素材获得抗性
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(91600003,2))
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
    e2:SetCountLimit(1)
    e2:SetTarget(c91600003.tg2)
    e2:SetOperation(c91600003.op2)
    c:RegisterEffect(e2)
end
function c91600003.ovfilter(c)
    return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsRank(2) and c:GetOverlayCount()>=5
end
-- 1
function c91600003.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:CheckRemoveOverlayCard(tp,4,REASON_COST) end
    c:RemoveOverlayCard(tp,4,4,REASON_COST)
end
function c91600003.filter1(c)
    return c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
function c91600003.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(c91600003.filter1,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
function c91600003.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c91600003.filter1),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end
-- 2
function c91600003.filter2(c)
    return c:IsCanOverlay()
end
function c91600003.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(c91600003.filter2,tp,LOCATION_HAND,0,1,nil) end
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
function c91600003.op2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local g=Duel.SelectMatchingCard(tp,c91600003.filter2,tp,LOCATION_HAND,0,1,1,nil)
    if #g==0 then return end
    if Duel.Overlay(c,g)==0 then return end
    local mask=0
    for tc in aux.Next(c:GetOverlayGroup()) do
        if tc:IsType(TYPE_MONSTER) then mask=mask|TYPE_MONSTER end
        if tc:IsType(TYPE_SPELL) then mask=mask|TYPE_SPELL end
        if tc:IsType(TYPE_TRAP) then mask=mask|TYPE_TRAP end
    end
    if mask==0 then return end
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e1:SetCode(EFFECT_IMMUNE_EFFECT)
    e1:SetRange(LOCATION_MZONE)
    e1:SetValue(c91600003.imval(mask))
    e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
    c:RegisterEffect(e1)
end
function c91600003.imval(mask)
    return function(e,re)
        return re and bit.band(re:GetActiveType(),mask)~=0
    end
end
