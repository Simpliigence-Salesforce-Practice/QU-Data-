trigger QuoteLineItemApprovalLock on QuoteLineItem (before insert, before update, before delete) {
    if (TriggerBypass.isDisabled('Disable_QuoteLineItemApprovalLock__c')) {
        return;
    }
    QuoteLineItemApprovalLockGuard.preventChanges(
        Trigger.isDelete ? null : Trigger.new,
        Trigger.isInsert ? null : Trigger.old
    );
}