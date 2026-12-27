-- 纯爱妖精·聪明妖精
function c91600001.initial_effect(c)
    -- 双召翻开额外
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(91600001,0))
    e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCode(EVENT_SUMMON_SUCCESS)
    e1:SetTarget(c91600001.tg1)
    e1:SetOperation(c91600001.op1)
    c:RegisterEffect(e1)
    local e2=e1:Clone()
    e2:SetCode(EVENT_SPSUMMON_SUCCESS)
    c:RegisterEffect(e2)
    -- 盖放速攻超量
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(91600001,1))
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_QUICK_O)
    e3:SetCode(EVENT_FREE_CHAIN)
    e3:SetRange(LOCATION_MZONE)
    e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
    e3:SetCountLimit(1)
    e3:SetTarget(c91600001.tg2)
    e3:SetOperation(c91600001.op2)
    c:RegisterEffect(e3)
end
-- 1
function c91600001.filter1(c,tp)
    return c:IsSetCard(0x18c) and c:IsType(TYPE_XYZ)
        and Duel.IsExistingMatchingCard(c91600001.filter11,tp,LOCATION_DECK,0,1,nil,c)
end
function c91600001.filter11(c,xc)
    return c:IsSetCard(0x18c) and c:IsType(TYPE_QUICKPLAY) and aux.IsCodeListed(xc,c:GetCode())
end
function c91600001.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_EXTRA,0)>=3 end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function c91600001.op1(e,tp,eg,ep,ev,re,r,rp)
    Duel.ShuffleExtra(tp)
    Duel.ConfirmExtratop(tp,3)
    local g=Duel.GetExtraTopGroup(tp,3)
    if #g==0 then return end
    local sg=g:Filter(c91600001.filter1,nil,tp)
    if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(91600001,2)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
        local xg=sg:Select(tp,1,1,nil)
        local xc=xg:GetFirst()
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local hg=Duel.SelectMatchingCard(tp,c91600001.filter11,tp,LOCATION_DECK,0,1,1,nil,xc)
        if #hg>0 then
            Duel.SendtoHand(hg,nil,REASON_EFFECT)
            Duel.ConfirmCards(1-tp,hg)
            Duel.ShuffleHand(tp)
        end
    end
    Duel.ShuffleExtra(tp)
end
-- 2
function c91600001.filter2(c,e,tp)
    return c:IsFacedown() and c:IsType(TYPE_QUICKPLAY) and c:IsSetCard(0x18c) and c:IsCanOverlay()
        and Duel.IsExistingMatchingCard(c91600001.filter21,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetCode())
end
function c91600001.filter21(c,e,tp,code)
    local sc=e:GetHandler()
    return aux.IsCodeListed(c,code) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
        and c:IsType(TYPE_XYZ) and sc:IsCanBeXyzMaterial(c) and Duel.GetLocationCountFromEx(tp,tp,sc,c)>0
end
function c91600001.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return aux.MustMaterialCheck(e:GetHandler(),tp,EFFECT_MUST_BE_XMATERIAL)
        and Duel.IsExistingMatchingCard(c91600001.filter2,tp,LOCATION_SZONE,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
function c91600001.op2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not aux.MustMaterialCheck(c,tp,EFFECT_MUST_BE_XMATERIAL) then return end
    if not c:IsRelateToEffect(e) or c:IsImmuneToEffect(e) or c:IsFacedown() or c:IsControler(1-tp) then return end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local g=Duel.SelectMatchingCard(tp,c91600001.filter2,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
    if #g==0 then return end
    Duel.ConfirmCards(1-tp,g)
    local sc=g:GetFirst()
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local sg=Duel.SelectMatchingCard(tp,c91600001.filter21,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,sc:GetCode())
    local tc=sg:GetFirst()
    if not tc then return end
    tc:SetMaterial(Group.FromCards(c))
    Duel.Overlay(tc,Group.FromCards(c))
    Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)
    tc:CompleteProcedure()
    if not sc:IsImmuneToEffect(e) and sc:IsCanOverlay() then
        sc:CancelToGrave()
        Duel.Overlay(tc,Group.FromCards(sc))
    end
end
