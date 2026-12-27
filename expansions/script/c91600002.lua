-- 亲历纯爱妖精·智慧妖精
function c91600002.initial_effect(c)
    aux.AddCodeList(c,91600004)
    aux.AddXyzProcedure(c,nil,2,2)
    c:EnableReviveLimit()
    -- 里侧卡变成超量素材
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(91600002,0))
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCountLimit(1)
    e1:SetTarget(c91600002.tg1)
    e1:SetOperation(c91600002.op1)
    c:RegisterEffect(e1)
    -- 取除素材观看对方卡组
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(91600002,1))
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_MZONE)
    e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
    e2:SetCountLimit(1)
    e2:SetTarget(c91600002.tg2)
    e2:SetOperation(c91600002.op2)
    c:RegisterEffect(e2)
end
-- 1
function c91600002.filter1(c)
    return c:IsFacedown() and c:IsCanOverlay()
end
function c91600002.tg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and c91600002.filter1(chkc) end
    if chk==0 then return e:GetHandler():GetOverlayGroup():IsExists(Card.IsCode,1,nil,91600004)
        and Duel.IsExistingTarget(c91600002.filter1,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,nil) end
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    Duel.SelectTarget(tp,c91600002.filter1,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,2,nil)
end
function c91600002.filter11(c,e)
    return not c:IsImmuneToEffect(e) and c:IsCanOverlay()
end
function c91600002.op1(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local g=Duel.GetTargetsRelateToChain():Filter(c91600002.filter11,nil,e)
    if c:IsRelateToChain() and #g>0 then
        for tc in aux.Next(g) do
            tc:CancelToGrave()
            local og=tc:GetOverlayGroup()
            if #og>0 then Duel.SendtoGrave(og,REASON_RULE) end
            Duel.Overlay(c,Group.FromCards(tc))
        end
    end
end
-- 2
function c91600002.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:GetOverlayCount()>0
        and Duel.CheckRemoveOverlayCard(tp,1,0,2,REASON_EFFECT)
        and Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>0 end
    Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
function c91600002.op2(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    if Duel.RemoveOverlayCard(tp,1,0,2,2,REASON_EFFECT)==0 then return end
    local ct=math.min(c:GetOverlayCount(),Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0))
    if ct>0 then Duel.SortDecktop(tp,1-tp,ct) end
end
