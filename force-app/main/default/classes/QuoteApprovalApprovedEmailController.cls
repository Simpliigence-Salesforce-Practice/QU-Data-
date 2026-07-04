public without sharing class QuoteApprovalApprovedEmailController {
    public Id quoteId { get; set; }

    private Quote quoteRecord;

    public Quote getQuoteRecord() {
        if (quoteRecord == null && quoteId != null) {
            quoteRecord = [
                SELECT Id, Name, QuoteNumber, Status,
                    Owner.Name,
                    Account.Owner.Name,
                    Opportunity.Name,
                    Opportunity.Region__c
                FROM Quote
                WHERE Id = :quoteId
                LIMIT 1
            ];
        }
        return quoteRecord;
    }

    public String getQuoteUrl() {
        if (quoteId == null) {
            return null;
        }

        return URL.getOrgDomainUrl().toExternalForm()
            + '/lightning/r/Quote/'
            + EncodingUtil.urlEncode(String.valueOf(quoteId), 'UTF-8')
            + '/view';
    }

    public String getQuoteNumber() {
        Quote record = getQuoteRecord();
        return record == null ? null : record.QuoteNumber;
    }

    public String getQuoteName() {
        Quote record = getQuoteRecord();
        return record == null ? null : record.Name;
    }

    public String getQuoteOwnerName() {
        Quote record = getQuoteRecord();
        return record == null || record.Owner == null ? null : record.Owner.Name;
    }

    public String getAccountOwnerName() {
        Quote record = getQuoteRecord();
        return record == null || record.Account == null || record.Account.Owner == null
            ? null
            : record.Account.Owner.Name;
    }

    public String getOpportunityName() {
        Quote record = getQuoteRecord();
        return record == null || record.Opportunity == null ? null : record.Opportunity.Name;
    }

    public String getRegion() {
        Quote record = getQuoteRecord();
        return record == null || record.Opportunity == null ? null : record.Opportunity.Region__c;
    }
}