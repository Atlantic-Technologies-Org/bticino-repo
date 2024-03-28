/**
 * @File Name          : TEST_BS_GenereTrattativa.cls
 * @Description        :
 * @Author             : eclemente
 * @Group              :
 * @Last Modified By   : eclemente
 * @Last Modified On   : 2019-5-29 10:38:18
 * @Modification Log   :
 *==============================================================================
 * Ver         Date                     Author                    Modification
 *==============================================================================
 * 1.0    2019-5-29 09:35:34   eclemente     Initial Version
**/
@isTest
public class TEST_BS_GenereTrattativa {

    @isTest
    public static void test_verifyIsAccountEnabled(){
        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;
        Test.startTest();
        BS_GeneraTrattativa.verifyIsAccountEnabled(opp.Id);
        BS_GeneraTrattativa.verifyUserAccess(UserInfo.getUserId());
        UtilTrattativa.miniFakeMeth();

        Test.stopTest();

    }
    @isTest
    public static void test_recuperaAccount(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
        acc.Z_Partita_IVA__c = '09315660960';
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c ='M1';
        insert acc;


        Account acc1 = new Account();
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'Acc test1';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = '';
        acc1.BillingStreet = 'VIA PROV';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Macrocategoria__c='ST';
        acc1.Z_MacroCat__c='ST';
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c = 'Test1';
        acc1.Z_MacroArea__c ='M1';
        insert acc1;

        acc.Z_Sede_MO__c = acc1.Id;
        update acc;

        Test.startTest();
        BS_GeneraTrattativa.disattivaCumulare(acc1.Id);
        BS_GeneraTrattativa.recuperaAccount(acc.Id, '');
        BS_GeneraTrattativa.recuperaAccount(acc.Id, 'MO');
        BS_GeneraTrattativa.recuperaAccount(acc.Id, 'MR01');
        BS_GeneraTrattativa.recuperaAccount(acc.Id, 'MR02');
        BS_GeneraTrattativa.recuperaAccount(acc.Id, 'MR03');
        Test.stopTest();

    }
    @isTest
    public static void test_generaRighe(){

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();



        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        Account acc = [SELECT id, Z_MacroCat__c FROM Account WHERE Id=:opp.AccountId];//BICSWITCHON
        acc.Z_MacroCat__c = 'ST';//BICSWITCHON
        update acc;//BICSWITCHON

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '05';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        Test.startTest();
        BS_GeneraTrattativa.generaRighe(opp.Id);
        BS_GeneraTrattativa.retrieveTrattativaFromProduct(sottogruppo.Id);
        List<String> prodottiIdList = new List<String>();
        prodottiIdList.add(sottogruppo.Id);
        BS_GeneraTrattativa.popolaProdottoName(prodottiIdList);
        Test.stopTest();
    }
    @isTest
    public static void test_calcolaMotivoSpesa(){
        String  OBJ_NAME = 'Trattativa__c';
        String  CTRL_FIELD_NAME = 'Tipo_Trattativa__c';
        String  DEP_FIELD_NAME = 'Motivo_Spesa__c';
        String  CTRL_SELECTED_VALUE = '10';

        Test.startTest();
        BS_GeneraTrattativa.calcolaMotivoSpesa(OBJ_NAME, CTRL_FIELD_NAME, DEP_FIELD_NAME, CTRL_SELECTED_VALUE);
        Test.stopTest();
    }
    @isTest
    public static void test_picklistTrattativa(){
        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id=:Userinfo.getuserId() LIMIT 1];

        UserPermission__c upCS = new UserPermission__c(GestisciTrattativa__c=true);
        insert upCS;

        Z_MDN__c righe = new Z_MDN__c();
        righe.Z_Codice__c = 'test';
        insert righe;

        Z_Abilitazioni_MDN__c abimdn = new  Z_Abilitazioni_MDN__c();
        abimdn.Z_Attiva__c = true;
        abimdn.Z_Region__c = currentUser.Z_Area__c;
        abimdn.Z_MDN__c = righe.Z_Codice__c;
        insert abimdn;

        Z_Abilitazione_Profili_MDN__c abi = new Z_Abilitazione_Profili_MDN__c();
        abi.Z_Id_Profilo__c = 't';
        abi.Z_Nome_profilo__c = currentUser.Profile.Name;
        abi.Abilitazioni_MDN__c = abimdn.Id;
        abi.Z_Operazione__c = 'Creazione';
        insert abi;

        Test.startTest();
        BS_GeneraTrattativa.picklistTrattativa();
        BS_GeneraTrattativa.dependentPicklistTrattativa();
        Test.stopTest();
    }
    @isTest
    public static void test_generaTrattative(){
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '05';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        String totalRigheList = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":true,"isNegArt":false,"isQMC":false,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + prod2.Id +'","prodottoName":"TIPLUG","prodottoRTName":"Gruppo","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"realUnitPrice":45454.8182,"realQta":1,"unitPrice":45454.8182,"tipoTrattativa":"06","modalitaRecupero":"MR01","ggId":"'+opp.AccountId+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false,"qtaKitTemplateTO":2}]';


        Test.startTest();
        BS_GeneraTrattativa.generaTrattative(totalRigheList, opp);
        BS_GeneraTrattativa.calcolaRighe(totalRigheList, totalRigheList, opp);


        Test.stopTest();
    }

    @isTest
    public static void test_generaTrattative2(){
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '05';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;


        String totalRigheList2 = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":false,"isNegArt":false,"isQMC":true,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + prod2.Id +'","prodottoName":"TIPLUG","prodottoRTName":"Articolo","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"realUnitPrice":45454.8182,"realQta":1,"unitPrice":45454.8182,"tipoTrattativa":"12","modalitaRecupero":"MR01","ggId":"'+opp.AccountId+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false,"qtaKitTemplateTO":2}]';


        Test.startTest();
        BS_GeneraTrattativa.generaTrattative(totalRigheList2, opp);
        BS_GeneraTrattativa.calcolaRighe(totalRigheList2, totalRigheList2, opp);


        Test.stopTest();
    }

    @isTest
    public static void test_generaTrattative3(){
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '05';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        String totalRigheList3 = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":false,"isNegArt":true,"isQMC":true,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + prod2.Id +'","prodottoName":"TIPLUG","prodottoRTName":"Gruppo","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"unitPrice":45454.8182,"realUnitPrice":45454.8182,"realQta":1,"tipoTrattativa":"12","modalitaRecupero":"MR01","ggId":"'+opp.AccountId+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false,"ScontoVD1":1,"ScontoVD2":1,"ScontoVD3":1,"qtaKitTemplateTO":2}]';


        Test.startTest();
        BS_GeneraTrattativa.generaTrattative(totalRigheList3, opp);
        BS_GeneraTrattativa.calcolaRighe(totalRigheList3, totalRigheList3, opp);


        Test.stopTest();
    }
    @isTest
    public static void test_calcolaScontoGG() {
        try {
            List<Decimal> lstDec = BS_GeneraTrattativa.calcolaScontoGG('55-11', 'codiceStruttura','test');
        }
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
    }

    @isTest
    public static void test_generaTrattative4(){
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '05';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        String totalRigheList4 = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":false,"isNegArt":false,"isQMC":true,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + prod2.Id +'","prodottoName":"TIPLUG","prodottoRTName":"Squadra","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"unitPrice":45454.8182,"realUnitPrice":45454.8182,"realQta":1,"tipoTrattativa":"12","modalitaRecupero":"MR01","ggId":"'+opp.AccountId+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false,"ScontoVD1":1,"ScontoVD2":1,"ScontoVD3":1,"qtaKitTemplateTO":2}]';

        Test.startTest();
        BS_GeneraTrattativa.generaTrattative(totalRigheList4, opp);
        BS_GeneraTrattativa.calcolaRighe(totalRigheList4, totalRigheList4, opp);


        Test.stopTest();
    }

    @isTest
    public static void test_salvaTrattative(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc1.Id;
        trat.GG_Punto_Vendita__c = acc1.Id;
        trat.Sede_Invio_MO_NC__c = acc1.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        insert trat;

        Trattativa__c trat2 = new Trattativa__c();
        trat2.Fase__c = '03';
        trat2.Famiglia_Articolo__c='Famiglia';
        trat2.Tipo_Trattativa__c = '05';
        trat2.Modalita_Recupero__c='MR02';
        trat2.Canale__c='Sell out';
        trat2.Descrizione__c='Test';
        trat2.Cliente__c= acc1.Id;
        trat2.GG_Punto_Vendita__c = acc1.Id;
        trat2.Sede_Invio_MO_NC__c = acc1.Id;
        trat2.Motivo_Spesa__c='21';
        trat2.Anno_Dal__c='2019';
        trat2.Anno_Al__c='2020';
        trat2.Mese_Al__c='11';
        trat2.Mese_Dal__c='11';
        trat2.RecordTypeId=listRt[0].Id;
        Test.startTest();
        trat2.Periodo_Dal__c = dtFrom;
        trat2.Periodo_Al__c = dtTo;
        insert trat2;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;

        Id pricebookId = Test.getStandardPricebookId();

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        mdnRighe.Z_Gruppo__c = gruppop.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_RecordType_prodotto__c = '012200000009R8EAAU';
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;

        List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
        List<Trattativa__c> listTrattative = new List<Trattativa__c>();
        listTrattative.add(trat);
        listTrattative.add(trat2);
        listRighe.add(mdnRighe);

        BS_GeneraTrattativa.salvaTrattative(listTrattative, listRighe, opp);

        Test.stopTest();
    }

    @IsTest
    public static void test(){
        BS_GeneraTrattativa.WsWrapper test = new BS_GeneraTrattativa.WsWrapper(null,null); 
        BS_GeneraTrattativa.RigaWrapper rw = new BS_GeneraTrattativa.RigaWrapper();
        BS_GeneraTrattativa.motiviSpesaByRt();
    }

    @isTest
    public static void test_salvaTrattativeVenditaAlBanco(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;

        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Vendita_al_banco').getRecordTypeId();
        insert opp;
        opp = [SELECT id,RecordTypeDevName__c,AccountId,stageName,Z_Canale__c,Z_Famiglia_Articolo__c,Name,Z_Valido_dal__c,Z_Val_al__c,CloseDate,Cantiere_citta__c,Cantiere_provincia__c,Cantiere_Nazione__c FROM Opportunity where id = :opp.Id];
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];

        List<Trattativa__c> listTratNew = new List<Trattativa__c>();
        
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc1.Id;
        trat.GG_Punto_Vendita__c = acc1.Id;
        trat.Sede_Invio_MO_NC__c = acc1.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        //insert trat;
        listTratNew.add(trat);

        Trattativa__c trat2 = new Trattativa__c();
        trat2.Fase__c = '03';
        trat2.Famiglia_Articolo__c='Famiglia';
        trat2.Tipo_Trattativa__c = '05';
        trat2.Modalita_Recupero__c='MR02';
        trat2.Canale__c='Sell out';
        trat2.Descrizione__c='Test';
        trat2.Cliente__c= acc1.Id;
        trat2.GG_Punto_Vendita__c = acc1.Id;
        trat2.Sede_Invio_MO_NC__c = acc1.Id;
        trat2.Motivo_Spesa__c='21';
        trat2.Anno_Dal__c='2019';
        trat2.Anno_Al__c='2020';
        trat2.Mese_Al__c='11';
        trat2.Mese_Dal__c='11';
        trat2.RecordTypeId=listRt[0].Id;

        trat2.Periodo_Dal__c = dtFrom;
        trat2.Periodo_Al__c = dtTo;
        //insert trat2;
        listTratNew.add(trat2);
        
        insert listTratNew;

        Test.startTest();
        
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;
        
        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;

        Id pricebookId = Test.getStandardPricebookId();

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;
        
        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        mdnRighe.Z_Gruppo__c = gruppop.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_RecordType_prodotto__c = '012200000009R8EAAU';
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;

        List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
        List<Trattativa__c> listTrattative = new List<Trattativa__c>();
        listTrattative.add(trat);
        listTrattative.add(trat2);
        listRighe.add(mdnRighe);

        BS_GeneraTrattativa.salvaTrattative(listTrattative, listRighe, opp);

        Test.stopTest();
    }

    @isTest
    public static void test_salvaTrattativePromo(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        WFCAFGUtilities.stop = true;
        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;

        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Promo').getRecordTypeId();
        insert opp;
        opp = [SELECT id,RecordTypeDevName__c,AccountId,stageName,Z_Canale__c,Z_Famiglia_Articolo__c,Name,Z_Valido_dal__c,Z_Val_al__c,CloseDate,Cantiere_citta__c,Cantiere_provincia__c,Cantiere_Nazione__c FROM Opportunity where id = :opp.Id];

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];
    
        List<Trattativa__c> listTratNew = new List<Trattativa__c>();
        
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc1.Id;
        trat.GG_Punto_Vendita__c = acc1.Id;
        trat.Sede_Invio_MO_NC__c = acc1.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        //insert trat;
        listTratNew.add(trat);

        Trattativa__c trat2 = new Trattativa__c();
        trat2.Fase__c = '03';
        trat2.Famiglia_Articolo__c='Famiglia';
        trat2.Tipo_Trattativa__c = '05';
        trat2.Modalita_Recupero__c='MR02';
        trat2.Canale__c='Sell out';
        trat2.Descrizione__c='Test';
        trat2.Cliente__c= acc1.Id;
        trat2.GG_Punto_Vendita__c = acc1.Id;
        trat2.Sede_Invio_MO_NC__c = acc1.Id;
        trat2.Motivo_Spesa__c='21';
        trat2.Anno_Dal__c='2019';
        trat2.Anno_Al__c='2020';
        trat2.Mese_Al__c='11';
        trat2.Mese_Dal__c='11';
        trat2.RecordTypeId=listRt[0].Id;

        trat2.Periodo_Dal__c = dtFrom;
        trat2.Periodo_Al__c = dtTo;
        //insert trat2;
        listTratNew.add(trat2);
        insert listTratNew;
        
        Test.startTest();
        
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;
        
        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;

        Id pricebookId = Test.getStandardPricebookId();

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        mdnRighe.Z_Gruppo__c = gruppop.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_RecordType_prodotto__c = '012200000009R8EAAU';
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;

        List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
        List<Trattativa__c> listTrattative = new List<Trattativa__c>();
        listTrattative.add(trat);
        listTrattative.add(trat2);
        listRighe.add(mdnRighe);

        BS_GeneraTrattativa.salvaTrattative(listTrattative, listRighe, opp);

        Test.stopTest();
    }

    @TestSetup
    static void generateData(){

        system.runAs(new User(Id=UserInfo.getUserId())){

            Id pricebookId = Test.getStandardPricebookId();
            PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
            cs.StandardPricebookID__c=pricebookId;
            insert cs;
            
            TestMethod_Data.createUtilityCustomSetting();
        }

    }

    @isTest
    public static void test_generaTrattative5(){
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        
        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        opp.AccountId = acc1.Id;
        opp.QtaKitTemplateTO__c = 2;
        insert opp;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '05';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5,
                QuantityMDNKitOriginalPromo__c = 2,
                Canale_di_Vendita__c = 'VD'
        );
        insert oli;
        Utility__c util = [SELECT Id FROM Utility__c LIMIT 1];
        util.Macrocategorie__c = 'GG';
        update util;
        Test.startTest();
        BS_GeneraTrattativa.generaRighe(opp.Id);
        Test.stopTest();
    }


/*
    @testSetup
    static void generateData(){

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();

        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        insert opp;
        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.z_account__c= opp.AccountId;
        p1.name= 'ZZ_Prg_Prova';
        p1.z_tipo_di_opportunita__c='LAVORO';
        p1.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
        p1.z_apertura_effettiva_del_progetto__c=Date.today();
        p1.z_mercato__c='TERZIARIO';
        p1.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
        p1.Z_Categoria_Lavoro__c = 'STADIO';
        p1.z_potenziale_ie__c=17000;
        p1.z_indirizzo__c='via Brioschi';
        p1.z_citta__c='Varese';
        p1.z_cap__c='21100';
        p1.z_provincia__c='VA';
        p1.z_nazione__c='IT';
        p1.Trimestre_primo_ordine__c = 'Q3 - 2025';
        p1.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
        p1.Z_Tipo_Lavoro__c = 'Nuovo';
        p1.Z_RegionCompetenza__c = 'R02';
        p1.Z_Chiusura_Prevista_Progetto__c = Date.Today();
        p1.Z_Potenziale_IE__c = 100;
        insert p1;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c=opp.AccountId;
        // trat.GG_Punto_Vendita__c = acc.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        insert trat;

        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;


        Product2 prod2 = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
            isActive = true,
            RecordTypeId = RecordTypeProduct2
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = articolo.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            Quantity = 5,
            PricebookEntryId = pbEntry.Id,
            TotalPrice = 120,
            PrezzoNetto__c = true
        );
        insert oli;

        Z_MDN__c righe = new Z_MDN__c();
        righe.Z_Codice__c = 'test';
        insert righe;

        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id=:Userinfo.getuserId() LIMIT 1];

        Z_Abilitazioni_MDN__c abimdn = new  Z_Abilitazioni_MDN__c();
        abimdn.Z_Attiva__c = true;
        abimdn.Z_Region__c = currentUser.Z_Area__c;
        insert abimdn;



        Z_Abilitazione_Profili_MDN__c abi = new Z_Abilitazione_Profili_MDN__c();
        abi.Z_Id_Profilo__c = 't';
        abi.Z_Nome_profilo__c = currentUser.Profile.Name;
        abi.Abilitazioni_MDN__c = abimdn.Id;
        abi.Z_Operazione__c = 'Creazione';
        insert abi;

        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        mdnRighe.Z_Gruppo__c = gruppop.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_RecordType_prodotto__c = '012200000009R8EAAU';
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;

    }

*/
/*
    static TestMethod void dumbmethod(){
        String myString;

        Map<String,String> tipiTrattativa = BS_GeneraTrattativa.picklistTrattativa()[0];
        Map<String,String> modalitaRecupero = BS_GeneraTrattativa.picklistTrattativa()[1];



        String objectType = 'test';
        String controllerName = 'p';
        String dependentFieldName;
        String parentValue;

        String modRecupero = 'MO';
        String modRecupero2 = 'NC';


        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        insert opp;


        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.z_account__c= opp.AccountId;
        p1.name= 'ZZ_Prg_Prova';
        p1.z_tipo_di_opportunita__c='LAVORO';
        p1.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
        p1.z_apertura_effettiva_del_progetto__c=Date.today();
        p1.z_mercato__c='TERZIARIO';
        p1.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
        p1.Z_Categoria_Lavoro__c = 'STADIO';
        p1.z_potenziale_ie__c=17000;
        p1.z_indirizzo__c='via Brioschi';
        p1.z_citta__c='Varese';
        p1.z_cap__c='21100';
        p1.z_provincia__c='VA';
        p1.z_nazione__c='IT';
        p1.Trimestre_primo_ordine__c = 'Q3 - 2025';
        p1.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
        p1.Z_Tipo_Lavoro__c = 'Nuovo';
        p1.Z_RegionCompetenza__c = 'R02';
        p1.Z_Chiusura_Prevista_Progetto__c = Date.Today();
        p1.Z_Potenziale_IE__c = 100;
        insert p1;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 2];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c=opp.AccountId;
        // trat.GG_Punto_Vendita__c = acc.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        insert trat;
*/


    //Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
    //Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
    //Id pricebookId = Test.getStandardPricebookId();
/*        
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;
        
        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;
        
        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;
        
        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;
        
        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;
        
        
        Product2 prod2 = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
            isActive = true,
            RecordTypeId = RecordTypeProduct2
        );
        insert prod2;
        
        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = articolo.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;
        
        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            Quantity = 5,
            PricebookEntryId = pbEntry.Id,
            TotalPrice = 120,
            PrezzoNetto__c = true
        );
        insert oli;
        
        Z_MDN__c righe = new Z_MDN__c();
        righe.Z_Codice__c = 'test';
        insert righe;
        
        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id=:Userinfo.getuserId() LIMIT 1];
        
        Z_Abilitazioni_MDN__c abimdn = new  Z_Abilitazioni_MDN__c();
        abimdn.Z_Attiva__c = true;
        abimdn.Z_Region__c = currentUser.Z_Area__c;
        insert abimdn;
        
        
        
        Z_Abilitazione_Profili_MDN__c abi = new Z_Abilitazione_Profili_MDN__c();
        abi.Z_Id_Profilo__c = 't';
        abi.Z_Nome_profilo__c = currentUser.Profile.Name;
        abi.Abilitazioni_MDN__c = abimdn.Id;
        abi.Z_Operazione__c = 'Creazione';
        insert abi;
        
        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_Macrofamiglia__c = macrofamiglia.Id;
        mdnRighe.Z_Gruppo__c = gruppop.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        mdnRighe.Z_Conflpadrefiglio__c = false;
        mdnRighe.Z_Da_Approvare__c = false;
        mdnRighe.Z_RecordType_prodotto__c = '012200000009R8EAAU';
        mdnRighe.Z_Articolo__c = false;
        insert mdnRighe;

Opportunity opp = [SELECT Id,AccountId FROM Opportunity LIMIT 1];
OpportunityLineItem oli = [SELECT Id FROM OpportunityLineItem LIMIT 1];
Product2 articolo = [SELECT Id,Z_Gruppo__c FROM Product2 WHERE Name = 'My Articolo' LIMIT 1];
                
        String totalRigheList = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":true,"isQMC":false,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + articolo.Id +'","prodottoName":"TIPLUG","prodottoRTName":"Gruppo","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"unitPrice":45454.8182,"tipoTrattativa":"06","modalitaRecupero":"MR01","ggId":"'+opp.AccountId+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false}]';
        String totalRigheList2 = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":false,"isQMC":false,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + articolo.Z_Gruppo__c +'","prodottoGruppoId":"'+articolo.Id+'","prodottoName":"TIPLUG","prodottoRTName":"Gruppo","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"unitPrice":45454.8182,"tipoTrattativa":"08","modalitaRecupero":"MR01","ggId":"'+opp.AccountId+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false}]';
        
        
        String OBJ_NAME = 'Trattativa__c';
        String  CTRL_FIELD_NAME = 'Tipo_Trattativa__c';
        String  DEP_FIELD_NAME = 'Motivo_Spesa__c';
        String  CTRL_SELECTED_VALUE = '10';
        
        Test.startTest();
        
        //BS_GeneraTrattativa.verifyIsAccountEnabled(opp.AccountId);
        //BS_GeneraTrattativa.recuperaAccount(opp.AccountId, modRecupero);
        //BS_GeneraTrattativa.recuperaAccount(opp.AccountId, modRecupero2);
        //BS_GeneraTrattativa.generaRighe(opp.Id);
        //BS_GeneraTrattativa.dependentPicklistTrattativa();
        //BS_GeneraTrattativa.picklistTrattativa();
        BS_GeneraTrattativa.generaTrattative(totalRigheList, opp);
        BS_GeneraTrattativa.generaTrattative(totalRigheList2, opp);
        //BS_GeneraTrattativa.calcolaMotivoSpesa(OBJ_NAME, CTRL_FIELD_NAME, DEP_FIELD_NAME, CTRL_SELECTED_VALUE);
        
        Test.stopTest();
    }
*/
/*
    static TestMethod void test3(){
    Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c ='M1';
        insert acc;



       Z_Progetto__c p1 = new Z_Progetto__c();
        p1.z_account__c= acc.Id;
        p1.name= 'ZZ_Prg_Prova';
        p1.z_tipo_di_opportunita__c='LAVORO';
        p1.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
        p1.z_apertura_effettiva_del_progetto__c=Date.today();
        p1.z_mercato__c='TERZIARIO';
        p1.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
        p1.Z_Categoria_Lavoro__c = 'STADIO';
        p1.z_potenziale_ie__c=17000;
        p1.z_indirizzo__c='via Brioschi';
        p1.z_citta__c='Varese';
        p1.z_cap__c='21100';
        p1.z_provincia__c='VA';
        p1.z_nazione__c='IT';
        p1.Trimestre_primo_ordine__c = 'Q3 - 2025';
        p1.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
        p1.Z_Tipo_Lavoro__c = 'Nuovo';
        p1.Z_RegionCompetenza__c = 'R02';
        p1.Z_Chiusura_Prevista_Progetto__c = Date.Today();
        p1.Z_Potenziale_IE__c = 100;
        insert p1;
        

        Opportunity opp = new Opportunity();
        opp.CloseDate = system.today();
        opp.Tipologia__c = 'Mercato';
        opp.StageName = 'Qualifica';
        opp.Name = p1.Name;
        opp.AccountId = acc.Id;
        opp.Z_Anagrcant__c = p1.Z_citta__c + ', ' + p1.Z_CAP__c + ', ' + p1.Z_Provincia__c;
        opp.Z_Lotto__c = 11;
        opp.Z_tipoall__c = p1.Z_Tipo_Lavoro__c;
        opp.Z_Settmerc__c = p1.Z_Settore_di_Mercato__c;                    
        opp.Z_Canale__c = Cost.CANALE_SELLOUT;
        opp.StageName = Cost.STAGE_PROPOSTA;
        opp.Z_Tipo_Negoziazione__c = '02';
        opp.Z_Famiglia_Articolo__c = 'Famiglia';
        opp.Z_idProg__c = p1.Id;
        opp.Z_Valido_dal__c = System.Today();
        insert opp;
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 2];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c=acc.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        insert trat;



        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();

        Id pricebookId = Test.getStandardPricebookId();

        Product2 prod = new Product2(
            Name = 'Product X',
            ProductCode = 'Pro-X',
            isActive = true,
            RecordTypeId = RecordTypeProduct
        );
        insert prod;

        PricebookEntry pbEntry = new PricebookEntry(
            Pricebook2Id = pricebookId,
            Product2Id = prod.Id,
            UnitPrice = 100.00,
            IsActive = true
        );
        insert pbEntry;

        OpportunityLineItem oli = new OpportunityLineItem(
            OpportunityId = opp.Id,
            Quantity = 5,
            PricebookEntryId = pbEntry.Id,
            TotalPrice = 120,
            PrezzoNetto__c = true
        );
        insert oli;

        Z_MDN__c righe = new Z_MDN__c();
        righe.Z_Codice__c = 'test';
        insert righe;

        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id=:Userinfo.getuserId() LIMIT 1];

        Z_Abilitazioni_MDN__c abimdn = new  Z_Abilitazioni_MDN__c();
        abimdn.Z_Attiva__c = true;
        abimdn.Z_Region__c = currentUser.Z_Area__c;
        abimdn.Z_BloccoCreazioneDa__c = Date.newInstance(2019 , 10 ,20);
        abimdn.Z_BloccoCreazioneA__c = Date.newInstance(2019 , 05 ,25);
        insert abimdn;



        Z_Abilitazione_Profili_MDN__c abi = new Z_Abilitazione_Profili_MDN__c();
        abi.Z_Id_Profilo__c = 't';
        abi.Z_Nome_profilo__c = currentUser.Profile.Name;
        abi.Abilitazioni_MDN__c = abimdn.Id;
        abi.Z_Operazione__c = 'Creazione';
        insert abi;

        List<Z_MDN__c> righeList = new List<Z_MDN__c>([SELECT Id FROM Z_MDN__c LIMIT 2]);

        Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = prod.Id;
        mdnRighe.Z_GG_Rif__c = acc.Id;
        mdnRighe.Z_Contributo__c = 200;
        mdnRighe.Z_NC_Oneshot__c = 'causale';
        insert mdnRighe;

        String totalRigheList = '[{"fasciaGG":35.95,"idWr":"'+oli.Id+'","isArticolo":false,"isPN":true,"isQMC":false,"isValidVd":false,"isVd":false,"listinoGG":29113.8111,"margineGG":48.9,"modalitaRecuperoMap":null,"nettoIQ":20000.12,"prodottoCodice":"CIV.","prodottoId":"' + prod.Id +'","prodottoName":"TIPLUG","prodottoRTName":"Squadra","qta":1,"recupero":0,"scontoBase":10,"scontoExtra":51.11,"scontoFinale":56,"scontoPromo":0,"tipiTrattativaMap":null,"unitPrice":45454.8182,"tipoTrattativa":"08","modalitaRecupero":"MR01","ggId":"'+acc.Id+'","scontoGG":70,"sconto1":70,"sconto2":0,"sconto3":0,"hasError":false}]';

        BS_GeneraTrattativa.RigaWrapper riga = new BS_GeneraTrattativa.RigaWrapper();

        Test.startTest();
        BS_GeneraTrattativa.generaTrattative(totalRigheList, opp);
        BS_GeneraTrattativa.calcolaRighe(totalRigheList, totalRigheList, opp);
        Test.stopTest();
    }
    */
}