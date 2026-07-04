public without sharing class QuoteApprovalAssignedEmailController {
    public Id quoteId { get; set; }

    private Quote quoteRecord;
    private List<QuoteLineItem> quoteLines;
    private List<LineRow> lineRows;
    private List<SummaryRow> summaryRows;

    public Quote getQuoteRecord() {
        if (quoteRecord == null && quoteId != null) {
            quoteRecord = [
                SELECT Id, Name, QuoteNumber, Status,
                    Owner.Name,
                    Account.Owner.Name,
                    Opportunity.Name,
                    Opportunity.Account.Owner.Name,
                    Opportunity.Rogers_Opp_ID__c,
                    Opportunity.Region__c
                FROM Quote
                WHERE Id = :quoteId
                LIMIT 1
            ];
        }
        return quoteRecord;
    }

    public String getApprovalUrl() {
        if (quoteId == null) {
            return null;
        }

        return URL.getOrgDomainUrl().toExternalForm()
            + '/lightning/cmp/c__quoteApprovalHistory?c__recordId='
            + EncodingUtil.urlEncode(String.valueOf(quoteId), 'UTF-8');
    }

    public List<QuoteLineItem> getQuoteLines() {
        if (quoteLines == null) {
            quoteLines = quoteId == null
                ? new List<QuoteLineItem>()
                : [
                    SELECT Id, Product2.Name, UnitPrice, ListPrice,
                        TCV__c, Total_Price__c, Net_TCV__c, Margin__c,
                        Custom_L3_Category__c, Custom_Product_Type__c,
                        Custom_Item_Name__c, Custom_Product_Description__c
                    FROM QuoteLineItem
                    WHERE QuoteId = :quoteId
                    ORDER BY SortOrder, CreatedDate
                    LIMIT 200
                ];
        }
        return quoteLines;
    }

    public List<SummaryRow> getSummaryRows() {
        if (summaryRows == null) {
            summaryRows = new List<SummaryRow>();
            for (QuoteLineItem line : getQuoteLines()) {
                summaryRows.add(new SummaryRow(line));
            }
        }
        return summaryRows;
    }

    public List<LineRow> getLineRows() {
        if (lineRows == null) {
            lineRows = new List<LineRow>();
            for (QuoteLineItem line : getQuoteLines()) {
                lineRows.add(new LineRow(line));
            }
        }
        return lineRows;
    }

    public Boolean getHasQuoteLines() {
        return !getQuoteLines().isEmpty();
    }

    public String getQuoteNumber() {
        Quote record = getQuoteRecord();
        return record == null ? null : record.QuoteNumber;
    }

    public String getQuoteName() {
        Quote record = getQuoteRecord();
        return record == null ? null : record.Name;
    }

    public String getAccountOwnerName() {
        Quote record = getQuoteRecord();
        if (record == null) {
            return null;
        }
        if (record.Account != null && record.Account.Owner != null) {
            return record.Account.Owner.Name;
        }
        return record.Opportunity == null || record.Opportunity.Account == null || record.Opportunity.Account.Owner == null
            ? null
            : record.Opportunity.Account.Owner.Name;
    }

    public String getQuoteOwnerName() {
        Quote record = getQuoteRecord();
        return record == null || record.Owner == null ? null : record.Owner.Name;
    }

    public String getOpportunityName() {
        Quote record = getQuoteRecord();
        return record == null || record.Opportunity == null ? null : record.Opportunity.Name;
    }

    public String getOpportunityNumber() {
        Quote record = getQuoteRecord();
        return record == null || record.Opportunity == null ? null : record.Opportunity.Rogers_Opp_ID__c;
    }

    public String getRegion() {
        Quote record = getQuoteRecord();
        return record == null || record.Opportunity == null ? null : record.Opportunity.Region__c;
    }

    private static String firstNonBlank(List<String> values) {
        for (String value : values) {
            if (!String.isBlank(value)) {
                return value;
            }
        }
        return '';
    }

    private static Decimal firstNonNull(List<Decimal> values) {
        for (Decimal value : values) {
            if (value != null) {
                return value;
            }
        }
        return null;
    }

    private static Decimal calculateMarginAmount(Decimal totalTcv, Decimal marginPercent) {
        if (totalTcv == null || marginPercent == null) {
            return 0;
        }
        return totalTcv * marginPercent / 100;
    }

    public class SummaryRow {
        public String productName { get; set; }
        public Decimal unitPrice { get; set; }
        public Decimal totalTcv { get; set; }
        public Decimal marginPercent { get; set; }
        public Decimal marginAmount { get; set; }

        public SummaryRow(QuoteLineItem line) {
            productName = firstNonBlank(new List<String>{
                line.Product2 == null ? null : line.Product2.Name,
                line.Custom_Item_Name__c,
                line.Custom_Product_Description__c,
                line.Custom_L3_Category__c,
                line.Custom_Product_Type__c
            });
            unitPrice = line.UnitPrice;
            totalTcv = firstNonNull(new List<Decimal>{ line.Total_Price__c, line.TCV__c });
            marginPercent = line.Margin__c;
            marginAmount = calculateMarginAmount(totalTcv, marginPercent);
        }
    }

    public class LineRow {
        public String productName { get; set; }
        public Decimal unitPrice { get; set; }
        public Decimal effectivePricingFloor { get; set; }
        public String lineFloorCheck { get; set; }
        public String floorPriceTripReason { get; set; }

        public LineRow(QuoteLineItem line) {
            productName = firstNonBlank(new List<String>{
                line.Product2 == null ? null : line.Product2.Name,
                line.Custom_Item_Name__c,
                line.Custom_Product_Description__c
            });
            unitPrice = line.UnitPrice;
        }
    }
}