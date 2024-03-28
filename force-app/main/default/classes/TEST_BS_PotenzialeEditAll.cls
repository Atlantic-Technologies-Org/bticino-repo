@isTest
public class TEST_BS_PotenzialeEditAll {
    @isTest
    public static void testController(){
        BS_PotenzialeEditAll test = new BS_PotenzialeEditAll();
        BS_PotenzialeEditAll.PermissionFieldWr test1 = new BS_PotenzialeEditAll.PermissionFieldWr();
        List<BS_PotenzialeEditAll.PermissionFieldWr> test2 = new list <BS_PotenzialeEditAll.PermissionFieldWr>();
        test2 = BS_PotenzialeEditAll.getPermissionField();
        Map<String,String> columns = BS_PotenzialeEditAll.getColumnsName();
        Map<String,String> helpText = BS_PotenzialeEditAll.getHelpText();
        List<Map<String,String>> inCap = BS_PotenzialeEditAll.getInCapitolato();
        List<Map<String,String>> inVend = BS_PotenzialeEditAll.getInVendor();
        List<Map<String,String>> stat = BS_PotenzialeEditAll.getStato();
        List<Map<String,String>> conc = BS_PotenzialeEditAll.getConcorrenti();
        List<Map<String,String>> fam = BS_PotenzialeEditAll.getFamiglia();

        Z_Nazione__c naz = new Z_Nazione__c();
        naz.Z_Codice__c ='IT';
		insert naz;
         
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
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
        acc.Z_Descrizione_Nazione__c = naz.Id;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        insert acc;   
        
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2020';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        insert prg;

        Z_Progetto__c prg1 = BS_PotenzialeEditAll.getProgetto(prg.Id);
        list<Potenziale__c> listPot = BS_PotenzialeEditAll.getPotenziali(prg.Id);
        Decimal a = BS_PotenzialeEditAll.getInitialTotFTC(prg.Id);
        Decimal b = BS_PotenzialeEditAll.getInitialTotPrev(prg.Id);
        Decimal c = BS_PotenzialeEditAll.getInitialTotBase(prg.Id);
        Decimal d = BS_PotenzialeEditAll.getInitialTotVenduto(prg.Id);
        Decimal e = BS_PotenzialeEditAll.getInitialTotVendutoManuale(prg.Id);
        Decimal f = BS_PotenzialeEditAll.getInitialTotVendutoSum(prg.Id);
        Decimal g = BS_PotenzialeEditAll.getInitialTotPres(prg.Id);

        boolean bool = BS_PotenzialeEditAll.getWritePermission(prg.Id);
        String str = JSON.serialize(listPot);
        BS_PotenzialeEditAll.savePotenziali(str);
        string new0 = BS_PotenzialeEditAll.saveNewPotenziale(prg.Id, '');
        //string new1 = BS_PotenzialeEditAll.saveNewPotenziale(prg.Id, 'String');
        
    }
}