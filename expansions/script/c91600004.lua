-- 纯爱妖精学习回忆
function c91600004.initial_effect(c)
    -- 盖放卡当回合发动
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(91600004,0))
    e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_HANDES_SELF)
    e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetCode(EVENT_FREE_CHAIN)
    e1:SetTarget(c91600004.tg1)
    e1:SetOperation(c91600004.op1)
    c:RegisterEffect(e1)
    -- 超量素材回收墓地
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(91600004,2))
    e2:SetCategory(CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_XMATERIAL+EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetCode(EVENT_PHASE+PHASE_END)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCondition(c91600004.con2)
    e2:SetTarget(c91600004.tg2)
    e2:SetOperation(c91600004.op2)
    c:RegisterEffect(e2)
end
-- 1
function c91600004.filter1(c)
    return c:IsFacedown() and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsStatus(STATUS_SET_TURN)
end
function c91600004.filter11(c,e,tp)
    return c:IsLevel(1) and c:IsType(TYPE_MONSTER) and c:IsSetCard(0x18c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function c91600004.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(c91600004.filter1,tp,LOCATION_SZONE,0,1,nil) end
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
function c91600004.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)
    local g=Duel.SelectMatchingCard(tp,c91600004.filter1,tp,LOCATION_SZONE,0,1,1,nil)
    if #g==0 then return end
    local tc=g:GetFirst()
    Duel.HintSelection(g)
    if tc:IsImmuneToEffect(e) then return end
    if tc:IsType(TYPE_QUICKPLAY) or tc:IsType(TYPE_TRAP) then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
        if tc:IsType(TYPE_QUICKPLAY) then
            e1:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
        else
            e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
        end
        e1:SetReset(RESET_EVENT+RESETS_STANDARD)
        tc:RegisterEffect(e1)
    end
    if Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil)
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(c91600004.filter11,tp,LOCATION_DECK,0,1,nil,e,tp)
        and Duel.SelectYesNo(tp,aux.Stringid(91600004,1)) then
        Duel.BreakEffect()
        if Duel.DiscardHand(tp,nil,1,1,REASON_EFFECT+REASON_DISCARD)>0 then
            Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
            local sg=Duel.SelectMatchingCard(tp,c91600004.filter11,tp,LOCATION_DECK,0,1,1,nil,e,tp)
            if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
        end
    end
end
-- 2
function c91600004.con2(e,tp,eg,ep,ev,re,r,rp)
    return e:GetHandler():IsSetCard(0x18c)
end
function c91600004.filter2(c)
    return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
function c91600004.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(c91600004.filter2,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function c91600004.op2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c91600004.filter2),tp,LOCATION_GRAVE,0,1,1,nil)
    if #g>0 then
        Duel.SendtoHand(g,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,g)
    end
end
