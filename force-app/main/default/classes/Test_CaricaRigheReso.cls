@isTest
public class Test_CaricaRigheReso {

    @isTest
    public static void testCarico(){        
        Z_RichiestaReso__c rReso = new Z_RichiestaReso__c(Z_Stato__c = 'Aperta',
                                                          Z_RagSocialeRitiroMerce__c = 'COMOLI XXX',
                                                          Z_Via__c = 'Via Roma, 30',
                                                          Z_CAP__c = '27100',
                                                          Z_Localita__c = 'Bergamo',
                                                          Z_Provincia__c = 'BG',
                                                          Z_Nazione__c = 'Italia',
                                                          Z_TelefonoNoRitiro__c = '3338894731'
                                                         );
        insert rReso;
        
 		//Primo metodo - list<RecordType> productRT = [Select id, developername, name from RecordType Where Name = 'Articolo' limit 10];
		Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Articolo').getRecordTypeId();

        product2 prodotto = new product2(Name='Nome Prodotto', ProductCode='OR-TJ5E00-44', RecordTypeId = RecordTypeProduct); //RecordTypeId = productRT[0].Id
        insert prodotto;
        
        ApexPages.currentPage().getParameters().put('Id',rReso.id);
        CaricaRigheReso cRigheReso = new CaricaRigheReso(new ApexPages.StandardController(rReso));
        cRigheReso.csvFileBody = Blob.valueOf('OR-TJ5E00-44;5');
        cRigheReso.importCSVFile();
    }
    
    @isTest
    public static void testFalsoCarico(){
        Z_RichiestaReso__c rReso = new Z_RichiestaReso__c(Z_Stato__c = 'Aperta',
                                                          Z_RagSocialeRitiroMerce__c = 'COMOLI XXX',
                                                          Z_Via__c = 'Via Roma, 30',
                                                          Z_CAP__c = '27100',
                                                          Z_Localita__c = 'Bergamo',
                                                          Z_Provincia__c = 'BG',
                                                          Z_Nazione__c = 'Italia',
                                                          Z_TelefonoNoRitiro__c = '3338894731'
                                                         );
        insert rReso;
    
        ApexPages.currentPage().getParameters().put('Id',rReso.id);
        CaricaRigheReso cRigheReso = new CaricaRigheReso(new ApexPages.StandardController(rReso));
        cRigheReso.importCSVFile();
    }
    
    @testSetup
	static void generateData(){
    
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
    
		Server__c servCS = TestMethod_Data.createServerCS();
   		insert servCS;
    
		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
		
		Emailtemplate emTempl;
		
		system.runAs(new User(Id=userInfo.getUserId())){
			//creazione email template
			emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
			insert emTempl;
		}
		
		//Inserimento custom setting email
		Email__c emCS = TestMethod_Data.createEmailCustomSetting();
		emCS.MailErrInvioPrivacy__c = emTempl.developerName;
		update emCS;
	}
}