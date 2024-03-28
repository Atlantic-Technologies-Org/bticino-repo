@isTest
public class TEST_RestPreventivoService {

    @testSetup
    static void generateData() {
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'AccToRetrieve';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        insert prod1;




        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='Test';
        listino.Z_Listino__c=Test.getStandardPricebookId();
        insert listino;
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = 'offToRetrieve';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        insert off;
    }


	@isTest
    public static void Test01(){
        Id optyId = [SELECT id from opportunity  LIMIT 1][0].Id;

        String productCode = [SELECT id, productCode from Product2 ][0].productCode;



        RestRequest request = new RestRequest();
        //bicbticino--quality.cs88.my.salesforce.com
		request.requestUri ='https://quality.cs88.my.salesforce.com/services/apexrest/Preventivo/v1';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody = Blob.valueOf('{"opportunityId":"'+optyId+'","ownerId":"'+UserInfo.getUserId()+'","tipo":"Generico","preventivoId":"","sistemaOrigine":"PSE","creaNegoziazione":false,"creazioneInCorso":"false","stato":"In Lavorazione","gruppiOfferta":[{"nomeGruppoOfferta":"CRT01","descrizione":"CRT 01","righePreventivo":[{"prodotto":"'+productCode+'","quantita":1,"prezzoMinimo":true,"prezzo":123.2454}]}]}');//'+off.Id+'
		RestContext.request = request;
        RestContext.response = new RestResponse();
        RestPreventivoService.doPost();

        //String test02 = String.valueOf('{"opportunityId":"'+opp.Id+'","ownerId":"'+UserInfo.getUserId()+'","tipo":"Generico","preventivoId":"","sistemaOrigine":"PSE","creaNegoziazione":false,"stato":"In Lavorazione","gruppiOfferta":[{"nomeGruppoOfferta":"CRT01","descrizione":"CRT 01","righePreventivo":[{"prodotto":"'+prod1.ProductCode+'","quantita":1,"prezzoMinimo":true,"prezzo":123.2454}]}]}');
        //List<RestPreventivoRequestWrapper> righetotalList = (List<RestPreventivoRequestWrapper>)JSON.deserialize(test02, List<RestPreventivoRequestWrapper>.Class);


        //RestPreventivoRequestWrapper mirko1 = new RestPreventivoRequestWrapper();
        //RestPreventivoRequestWrapper mirko = new RestPreventivoRequestWrapper();

    }
	@isTest
    public static void Test02(){

        Id optyId = [SELECT id from opportunity  LIMIT 1][0].Id;
        Id offId = [SELECT id from z_offerta__c LIMIT 1][0].Id;
        Id accId = [SELECT id from Account ][0].Id;
        String productCode = [SELECT id, productCode from Product2 ][0].productCode;

        Test.startTest();
        RestRequest request = new RestRequest();
        //bicbticino--quality.cs88.my.salesforce.com
		request.requestUri ='https://quality.cs88.my.salesforce.com/services/apexrest/Preventivo/v1';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody = Blob.valueOf('{"opportunityId":"'+optyId+'","ownerId":"'+UserInfo.getUserId()+'","tipo":"Generico","preventivoId":"'+offId+'","noteFTC":"testNote","creazioneInCorso":"true","noteCliente":"testNote","preventivistaQdr":"'+accId+'","azione":"M","sistemaOrigine":"PSE","creaNegoziazione":false,"stato":"In Lavorazione","gruppiOfferta":[{"nomeGruppoOfferta":"CRT01","descrizione":"CRT 01","azioneGruppo":"A","righePreventivo":[{"prodotto":"'+productCode+'","quantita":1,"prezzoMinimo":true,"prezzo":123.2454}]}]}');//'+off.Id+'
		RestContext.request = request;
        RestContext.response = new RestResponse();
        RestPreventivoService.doPost();

		request = new RestRequest();
        //bicbticino--quality.cs88.my.salesforce.com
		request.requestUri ='https://quality.cs88.my.salesforce.com/services/apexrest/Preventivo/v1';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody = Blob.valueOf('{"opportunityId":"'+optyId+'","ownerId":"'+UserInfo.getUserId()+'","tipo":"Generico","preventivoId":"'+offId+'","noteFTC":"testNote","creazioneInCorso":"true","noteCliente":"testNote","preventivistaQdr":"'+accId+'","azione":"M","sistemaOrigine":"PSE","creaNegoziazione":false,"stato":"In Lavorazione","gruppiOfferta":[{"nomeGruppoOfferta":"CRT01","descrizione":"CRT 01","azioneGruppo":"A","righePreventivo":[{"prodotto":"'+productCode+'","quantita":1,"prezzoMinimo":true,"prezzo":123.2454}]}]}');//'+off.Id+'
		RestContext.request = request;
        RestContext.response = new RestResponse();
        RestPreventivoService.doPost();

        Test.stopTest();

        //String test02 = String.valueOf('{"opportunityId":"'+opp.Id+'","ownerId":"'+UserInfo.getUserId()+'","tipo":"Generico","preventivoId":"","sistemaOrigine":"PSE","creaNegoziazione":false,"stato":"In Lavorazione","gruppiOfferta":[{"nomeGruppoOfferta":"CRT01","descrizione":"CRT 01","righePreventivo":[{"prodotto":"'+prod1.ProductCode+'","quantita":1,"prezzoMinimo":true,"prezzo":123.2454}]}]}');
        //List<RestPreventivoRequestWrapper> righetotalList = (List<RestPreventivoRequestWrapper>)JSON.deserialize(test02, List<RestPreventivoRequestWrapper>.Class);


        //RestPreventivoRequestWrapper mirko1 = new RestPreventivoRequestWrapper();
        //RestPreventivoRequestWrapper mirko = new RestPreventivoRequestWrapper();

    }
}