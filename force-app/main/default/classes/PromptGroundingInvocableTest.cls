/**
 * Test class for PromptGroundingInvocable
 * Validates prompt grounding functionality including positive, negative, and bulk scenarios
 */
@isTest
private class PromptGroundingInvocableTest {

    // ─── Positive Tests ──────────────────────────────────────────────────

    /**
     * Test successful prompt generation with valid Account
     */
    @isTest
    static void shouldReturnPrompt_WhenValidAccountProvided() {
        // Given
        Account testAccount = new Account(Name = 'Test Account');
        
        PromptGroundingInvocable.Request req = new PromptGroundingInvocable.Request();
        req.relatedEntity = testAccount;

        List<PromptGroundingInvocable.Request> requests = new List<PromptGroundingInvocable.Request>{ req };

        // When
        Test.startTest();
        List<PromptGroundingInvocable.Response> responses = PromptGroundingInvocable.execute(requests);
        Test.stopTest();

        // Then
        Assert.areEqual(1, responses.size(), 'Should return one response');
        PromptGroundingInvocable.Response res = responses[0];
        Assert.areEqual('Account: Test Account', res.prompt, 'Prompt should contain Account name');
    }

    /**
     * Test bulk processing with multiple requests (251+ for trigger boundary testing)
     */
    @isTest
    static void shouldProcessBulk_When251Requests() {
        // Given
        List<PromptGroundingInvocable.Request> requests = new List<PromptGroundingInvocable.Request>();
        Integer requestCount = 251;

        for (Integer i = 0; i < requestCount; i++) {
            Account testAccount = new Account(Name = 'Account ' + i);
            PromptGroundingInvocable.Request req = new PromptGroundingInvocable.Request();
            req.relatedEntity = testAccount;
            requests.add(req);
        }

        // When
        Test.startTest();
        List<PromptGroundingInvocable.Response> responses = PromptGroundingInvocable.execute(requests);
        Test.stopTest();

        // Then
        Assert.areEqual(requestCount, responses.size(), 'Should return response for each request');

        for (Integer i = 0; i < requestCount; i++) {
            PromptGroundingInvocable.Response res = responses[i];
            Assert.areEqual('Account: Account ' + i, res.prompt, 'Response ' + i + ' should have correct prompt');
        }
    }

    // ─── Negative Tests ──────────────────────────────────────────────────

    /**
     * Test handling when Account is null
     */
    @isTest
    static void shouldReturnEmptyPrompt_WhenAccountIsNull() {
        // Given
        PromptGroundingInvocable.Request req = new PromptGroundingInvocable.Request();
        req.relatedEntity = null;

        List<PromptGroundingInvocable.Request> requests = new List<PromptGroundingInvocable.Request>{ req };

        // When
        Test.startTest();
        List<PromptGroundingInvocable.Response> responses = PromptGroundingInvocable.execute(requests);
        Test.stopTest();

        // Then
        Assert.areEqual(1, responses.size(), 'Should return one response');
        PromptGroundingInvocable.Response res = responses[0];
        Assert.areEqual('', res.prompt, 'Prompt should be empty when Account is null');
    }

    /**
     * Test mixed valid and null Accounts in bulk processing
     */
    @isTest
    static void shouldHandleMixedResults_WhenBulkProcessing() {
        // Given
        List<PromptGroundingInvocable.Request> requests = new List<PromptGroundingInvocable.Request>();

        // Add valid request
        PromptGroundingInvocable.Request validReq = new PromptGroundingInvocable.Request();
        validReq.relatedEntity = new Account(Name = 'Valid Account');
        requests.add(validReq);

        // Add null request
        PromptGroundingInvocable.Request nullReq = new PromptGroundingInvocable.Request();
        nullReq.relatedEntity = null;
        requests.add(nullReq);

        // Add another valid request
        PromptGroundingInvocable.Request validReq2 = new PromptGroundingInvocable.Request();
        validReq2.relatedEntity = new Account(Name = 'Another Account');
        requests.add(validReq2);

        // When
        Test.startTest();
        List<PromptGroundingInvocable.Response> responses = PromptGroundingInvocable.execute(requests);
        Test.stopTest();

        // Then
        Assert.areEqual(3, responses.size(), 'Should return three responses');

        // First response should have prompt
        Assert.areEqual('Account: Valid Account', responses[0].prompt, 'First response should have prompt');

        // Second response should be empty
        Assert.areEqual('', responses[1].prompt, 'Second response should be empty');

        // Third response should have prompt
        Assert.areEqual('Account: Another Account', responses[2].prompt, 'Third response should have prompt');
    }
}