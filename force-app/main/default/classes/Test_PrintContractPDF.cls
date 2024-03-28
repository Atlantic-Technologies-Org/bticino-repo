@IsTest
public class Test_PrintContractPDF {

    @IsTest
    public static void TestPrintContract(){
        
        String myString = 'StringToBlob{_qrcdoceimage_}';
    	Blob myBlob = Blob.valueOf(myString);
        
        Document doc = new Document();
        doc.Body = myBlob;
        doc.Name = 'BT_ImmobiliareMyHomeReady20';
        doc.DeveloperName = 'BT_ImmobiliareMyHomeReady20';
        doc.FolderId = [SELECT Id FROM Folder WHERE Name = 'Graphics'].Id;
        insert doc;
        List<Document> docs = [SELECT Body, CreatedDate FROM Document ORDER BY CreatedDate DESC LIMIT 100];
        System.debug('°°°docs: '+docs);
        Info_Contratto_PDF__mdt metadataContract = new Info_Contratto_PDF__mdt();
        metadataContract.Z_CodProdotto__c = 'BT-MHREADY5A';
        metadataContract.Z_Condizioni__c = 'BT_ImmobiliareMyHomeReady20';
        metadataContract.Z_Footer__c = 'footer.jpg';
        metadataContract.Z_Header__c = 'Logo_BT_stampa.jpg';
        metadataContract.Z_TestoFInale__c = 'Grazie per aver scelto i prodotti BTicino.';
        metadataContract.Z_TipoContratto__c = 'Estensione Garanzia';
        metadataContract.Z_TipoServizio__c = 'My Home';
        metadataContract.Z_Titolo__c = 'CONTRATTO DI ESTENSIONE DI GARANZIA';
        metadataContract.Z_DettaglioServizio__c = '';
        Account acc = TestMethod_Data.createAccount();
		insert acc;
        
        Contact ct = TestMethod_Data.creaContact(acc);
		insert ct;
        
        Asset a = new Asset();
        a.AccountId = acc.Id;
        a.ContactId = ct.Id;
        a.Name = 'Nome Prodotto';
        insert a;
        
        Contract contratto = TestMethod_Data.createContrattoInst(a, 'MH - Garanzie Estese Alto Automation');
        insert contratto;
        
        Z_RichiestaCodiceContratto__c RichiestaContratto = TestMethod_Data.createRichiestaCodiceContratto();
        insert RichiestaContratto;
        
        Z_CodiciContratto__c codiceContratto = TestMethod_Data.createCodiciContratto(RichiestaContratto);
        codiceContratto.Z_Contratto__c = contratto.Id;
        codiceContratto.Z_TipoServizio__c = '11';
        codiceContratto.Z_TipoContratto__c = '11';
        insert codiceContratto;

        ApexPages.currentPage().getParameters().put('ContrId', contratto.Id );
        ApexPages.currentPage().getParameters().put('codContrattoId', codiceContratto.Id );
        PrintContractPDF PrintContract = new PrintContractPDF();
        PrintContract.infoContratto = metadataContract;
        System.debug('§§§infoContrattoTest: '+PrintContract.infoContratto);
        PrintContract.getHeader();
        PrintContract.getFooter();
        PrintContract.getcondizContr();
    }
    
    @TestSetup
	static void generateData(){
        
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
    
		Server__c servCS = TestMethod_Data.createServerCS();
   		insert servCS;
		        
		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
		
		EmailTemplate emTempl;
		
		System.runAs(new User(Id=UserInfo.getUserId())){
			//creazione email template
			emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
			insert emTempl;
		}
		
		//Inserimento custom setting email
		Email__c emCS = TestMethod_Data.createEmailCustomSetting();
		emCS.MailErrInvioPrivacy__c = emTempl.DeveloperName;
		update emCS;

	}
}