// Simulates "Create Order from Quote" flow DML against a real Accepted quote.
// Wrapped in a savepoint + rollback so NOTHING persists.
Id quoteId = '0Q0Aq000003zgOnKAI'; // DemoQuote23Jun (Accepted, has line items)

Savepoint sp = Database.setSavepoint();
String stage = 'init';
try {
    Quote q = [
        SELECT Id, Name, AccountId, OwnerId, Pricebook2Id, OpportunityId, ExpirationDate,
               BillingCity, BillingCountry, BillingCountryCode, BillingPostalCode,
               BillingState, BillingStateCode, BillingStreet,
               ShippingCountry, ShippingCountryCode,
               Net_MRR__c, Net_TCV__c, OTC__c, TCV__c, Total_MRR__c
        FROM Quote WHERE Id = :quoteId
    ];

    List<QuoteLineItem> qlis = [
        SELECT Id, Contract_Period__c, Product2Id, PricebookEntryId, Quantity, UnitPrice, ListPrice,
               Bundle_Product__c, Cost_Type__c, Custom_Hierarchy_Level__c, Custom_Item_Name__c,
               Custom_L2_Category__c, Custom_L3_Category__c, Custom_L4_Category__c,
               Custom_Product_Description__c, Custom_Product_Type__c, Data_Center__c, Description,
               Discount, Existing_MRR__c, Existing_Quantity__c, Existing_TCV__c, Existing_Unit_Price__c,
               Is_Custom_Line_Item__c, MRR__c, Margin__c, Markup_Percent__c, Monthly_Total__c,
               Net_MRR__c, Net_TCV__c, Revenue_Type__c, Sub_Total__c, Supporting_Document_Provided__c,
               Total_Price__c, Vendor_Cost__c
        FROM QuoteLineItem WHERE QuoteId = :quoteId
    ];
    System.debug('Quote: ' + q.Name + ' | Line items: ' + qlis.size());

    // ---- max Contract_Period (Get_QLI_max_term_record, Desc, first) ----
    Decimal maxTerm = null;
    for (QuoteLineItem li : qlis) {
        if (li.Contract_Period__c != null && (maxTerm == null || li.Contract_Period__c > maxTerm)) {
            maxTerm = li.Contract_Period__c;
        }
    }
    System.debug('max_Contract_Period = ' + maxTerm);

    // ---- Create_Contract_Record ----
    stage = 'Create Contract';
    Contract c = new Contract(
        AccountId    = q.AccountId,
        ContractTerm = (maxTerm == null ? null : Integer.valueOf(maxTerm)),
        OwnerId      = q.OwnerId,
        Pricebook2Id = q.Pricebook2Id
    );
    insert c;
    System.debug('OK Contract created: ' + c.Id);

    // ---- Create_Order ----
    stage = 'Create Order';
    Order o = new Order(
        AccountId           = q.AccountId,
        BillingCity         = q.BillingCity,
        BillingCountry      = q.BillingCountry,
        BillingPostalCode   = q.BillingPostalCode,
        BillingState        = q.BillingState,
        BillingStreet       = q.BillingStreet,
        ContractId          = c.Id,
        EffectiveDate       = Date.today(),
        EndDate             = q.ExpirationDate,
        Net_MRR__c          = q.Net_MRR__c,
        Net_TCV__c          = q.Net_TCV__c,
        OTC__c              = q.OTC__c,
        OpportunityId       = q.OpportunityId,
        Pricebook2Id        = q.Pricebook2Id,
        QuoteId             = q.Id,
        ShippingCountry     = q.ShippingCountry,
        Status              = 'Unassigned',
        TCV__c              = q.TCV__c,
        Total_MRR__c        = q.Total_MRR__c
    );
    insert o;
    System.debug('OK Order created: ' + o.Id);

    // ---- Create_OrderItem (loop) ----
    stage = 'Create OrderItems';
    List<OrderItem> ois = new List<OrderItem>();
    for (QuoteLineItem li : qlis) {
        ois.add(new OrderItem(
            OrderId                       = o.Id,
            Bundle_Product__c             = li.Bundle_Product__c,
            Cost_Type__c                  = li.Cost_Type__c,
            Custom_Hierarchy_Level__c     = li.Custom_Hierarchy_Level__c,
            Custom_Item_Name__c           = li.Custom_Item_Name__c,
            Custom_L2_Category__c         = li.Custom_L2_Category__c,
            Custom_L3_Category__c         = li.Custom_L3_Category__c,
            Custom_L4_Category__c         = li.Custom_L4_Category__c,
            Custom_Product_Description__c = li.Custom_Product_Description__c,
            Custom_Product_Type__c        = li.Custom_Product_Type__c,
            Data_Centre__c                = li.Data_Center__c,
            Description                   = li.Description,
            Discount__c                   = li.Discount,
            Existing_MRR__c               = li.Existing_MRR__c,
            Existing_Quantity__c          = li.Existing_Quantity__c,
            Existing_TCV__c               = li.Existing_TCV__c,
            Existing_Unit_Price__c        = li.Existing_Unit_Price__c,
            Is_Custom_Line_Item__c        = li.Is_Custom_Line_Item__c,
            ListPrice                     = li.ListPrice,
            MRR__c                        = li.MRR__c,
            Margin__c                     = li.Margin__c,
            Markup_Percent__c             = li.Markup_Percent__c,
            Monthly_Total__c              = li.Monthly_Total__c,
            Net_MRR__c                    = li.Net_MRR__c,
            Net_TCV__c                    = li.Net_TCV__c,
            PricebookEntryId              = li.PricebookEntryId,
            Product2Id                    = li.Product2Id,
            Quantity                      = li.Quantity,
            QuoteLineItemId               = li.Id,
            Revenue_Type__c               = li.Revenue_Type__c,
            Sub_Total__c                  = li.Sub_Total__c,
            Supporting_Document_Provided__c = li.Supporting_Document_Provided__c,
            TCV__c                        = li.Total_Price__c,
            Term__c                       = li.Contract_Period__c,
            Third_Party_Cost__c           = li.Vendor_Cost__c,
            UnitPrice                     = li.UnitPrice
        ));
    }
    insert ois;
    System.debug('OK OrderItems created: ' + ois.size());

    System.debug('>>> SIMULATION PASSED — all DML succeeded.');
} catch (Exception e) {
    System.debug('>>> SIMULATION FAILED at stage [' + stage + ']: ' + e.getTypeName());
    System.debug('>>> MESSAGE: ' + e.getMessage());
} finally {
    Database.rollback(sp);
    System.debug('Rolled back — nothing persisted.');
}