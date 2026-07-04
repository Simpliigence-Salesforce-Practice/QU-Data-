/**
 * Central on/off switch for Apex triggers, backed by the Trigger_Control__c
 * hierarchy custom setting. Lets admins disable trigger logic during data
 * migration by checking a box (org-default or per-user) instead of redeploying.
 */
public without sharing class TriggerBypass {
    /**
     * @param disableFieldApiName API name of the per-trigger checkbox on
     *        Trigger_Control__c (e.g. 'Disable_QuoteApprovalDraftReset__c').
     * @return true when the master switch or the named trigger switch is on.
     */
    public static Boolean isDisabled(String disableFieldApiName) {
        Trigger_Control__c settings = Trigger_Control__c.getInstance();
        if (settings == null) {
            return false;
        }
        if (settings.Disable_All__c == true) {
            return true;
        }
        if (String.isBlank(disableFieldApiName)) {
            return false;
        }
        Object flag = settings.get(disableFieldApiName);
        return flag == true;
    }
}
