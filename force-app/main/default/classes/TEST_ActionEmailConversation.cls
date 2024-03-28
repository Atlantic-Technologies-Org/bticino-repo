@isTest
public class TEST_ActionEmailConversation {

    @TestSetup
    static void setup(){

        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        
        Product2 newProduct = new Product2();
		newProduct.Name = 'test';
        newProduct.productCode = 'test';
        newProduct.IsActive = true;
		insert newProduct;
        
		Z_ImpCritico__c newCaseIT = new Z_ImpCritico__c(Name = 'Test 123');
        
		insert newCaseIT;

		Action__c newAction = new Action__c();
		newAction.Name = 'test';
		newAction.Case__c = newCaseIT.Id;
        newAction.Product__c = newProduct.Id;
		newAction.ST_Type__c = 'Dissatisfaction';
		newAction.ST_Subtype__c = 'Product Dissatisfaction';
        newAction.SolutioActionId__c = 'test';
        newAction.ExpertName__c = UserInfo.getUserId();
		insert newAction;
    }

    @isTest
    static void testMethods(){

        ActionEmailConversation actEmailConv = new ActionEmailConversation();

        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope envelope = new Messaging.InboundEnvelope();
        List<String> sentTo = new List<String>();

        Action__c action = [SELECT Id, Name FROM Action__c limit 1];
        
        sentTo.add('test@email.com');
        List<String> ccEmails = new List<String>();
        ccEmails.add('a@b.com');
        email.toAddresses = sentTo;
        email.ccAddresses  = ccEmails;
        email.fromAddress = 'test@email.com';
        email.subject = 'ref#IT-' + action.Name;
        email.plainTextBody = 'Hello, this a test email body. for testing purposes only. Bye';
        envelope.fromAddress = 'test@email.com';

        Messaging.InboundEmail.BinaryAttachment singleBinaryAttach = new Messaging.InboundEmail.BinaryAttachment();
        singleBinaryAttach.fileName = 'test bin attach';
        singleBinaryAttach.body = Blob.valueOf('qwertyuiop');
        email.BinaryAttachments = new Messaging.InboundEmail.BinaryAttachment[]{(singleBinaryAttach)};

        Messaging.InboundEmail.TextAttachment singleTextAttach = new Messaging.InboundEmail.TextAttachment();
        singleTextAttach.fileName = 'test text attach';
        singleTextAttach.body = 'qwertyuiop';
        email.TextAttachments = new Messaging.InboundEmail.TextAttachment[]{(singleTextAttach)};

        actEmailConv.handleInboundEmail(email, envelope);
    }
}