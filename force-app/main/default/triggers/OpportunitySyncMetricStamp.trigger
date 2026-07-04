trigger OpportunitySyncMetricStamp on Opportunity (after insert, after update) {
    if (TriggerBypass.isDisabled('Disable_OpportunitySyncMetricStamp__c')) {
        return;
    }
    QuoteSyncMetricStampService.stampForSyncedQuoteChanges(Trigger.new, Trigger.oldMap);
}