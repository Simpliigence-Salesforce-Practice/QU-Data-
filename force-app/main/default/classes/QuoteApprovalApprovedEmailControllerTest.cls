@IsTest
private class QuoteApprovalApprovedEmailControllerTest {
    @IsTest
    static void buildsApprovedEmailTemplateDataFromQuote() {
        Account account = new Account(Name = 'Approved Email Account');
        insert account;

        Contact contact = new Contact(
            FirstName = 'Approved',
            LastName = 'Contact',
            AccountId = account.Id
        );
        insert contact;

        Opportunity opportunity = new Opportunity(
            Name = 'Approved Email Opportunity',
            AccountId = account.Id,
            Primary_Contact__c = contact.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opportunity;

        Quote quoteRecord = new Quote(
            Name = 'Approved Email Quote',
            OpportunityId = opportunity.Id,
            ContactId = contact.Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Approved'
        );
        insert quoteRecord;

        QuoteApprovalApprovedEmailController controller = new QuoteApprovalApprovedEmailController();
        controller.quoteId = quoteRecord.Id;

        System.assertEquals('Approved Email Quote', controller.getQuoteName());
        System.assert(controller.getQuoteUrl().contains('/lightning/r/Quote/'));
        System.assert(controller.getQuoteUrl().contains(String.valueOf(quoteRecord.Id)));
        System.assert(
            controller.getOpportunityName().contains('Approved Email Opportunity'),
            'The approved email controller should expose the quote opportunity name.'
        );
        System.assertEquals('Approved Email Quote', controller.getQuoteName());
    }

    @IsTest
    static void handlesBlankQuoteId() {
        QuoteApprovalApprovedEmailController controller = new QuoteApprovalApprovedEmailController();

        System.assertEquals(null, controller.getQuoteUrl());
        System.assertEquals(null, controller.getQuoteName());
        System.assertEquals(null, controller.getQuoteNumber());
    }
}