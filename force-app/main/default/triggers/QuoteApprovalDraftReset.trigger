trigger QuoteApprovalDraftReset on Quote (before update) {
    if (TriggerBypass.isDisabled('Disable_QuoteApprovalDraftReset__c')) {
        return;
    }
    QuoteApprovalDraftResetHandler.preventPendingApprovalEdits(Trigger.new, Trigger.oldMap);
    QuoteApprovalDraftResetHandler.populateApprovalSummaryOnInReview(Trigger.new, Trigger.oldMap);
    QuoteApprovalDraftResetHandler.clearApprovalSummaryOnDraft(Trigger.new, Trigger.oldMap);
}