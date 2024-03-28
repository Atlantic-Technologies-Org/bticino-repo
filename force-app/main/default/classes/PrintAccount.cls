/**
 * Test classes: Test_Print
 */
public class PrintAccount {

    public Account acc {get;set;}
    public Z_Qualifica_Contatto__c mansione {get;set;}
    List<Contact> nomList = new List<Contact>(); 
    List<Z_Codice_Cliente_Bic_Esic__c> codCliEsicList = new List<Z_Codice_Cliente_Bic_Esic__c>(); 
    public List<nominativo> nom {get;set;}
    public List<codCliBicEsic> codSic {get;set;}

    public User uOwner {get;set;}
    public User uRifCod {get;set;}
    public Account accAppGruppo {get;set;}
    public Account accAppCons {get;set;}
    public Z_Nazione__c descNaz {get;set;}
    public String indLoca {get;set;}
    public String accTerritory {get;set;}
    public User uCreatedBy {get;set;}
    public User uLastModify {get;set;} 
    public User uPrint {get;set;}    
    public String dateNow {get;set;} 
    public String logoBTPath {get;set;}
    public String idAccount; 
    public Boolean ADSF_Validated {get;set;}
    public String ADSF_Status {get;set;}
      
    //public PrintAccount(ApexPages.StandardController ctrl)
    public PrintAccount()
    {
        idAccount=ApexPages.CurrentPage().GetParameters().get('idAcc');
        dateNow=datetime.now().format('dd/MM/yyyy');
        acc = [SELECT   Id, OwnerId, Name, Z_Stato_Cliente__c, Z_IDCliente__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c,
                        //26/06/18 EScudo: Changed Z_Region__c with Z_MacroArea__c
                        Z_Canale_Territori__c, Z_MacroArea__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c, Z_Flag_Gruppo__c, Z_Gruppo__c, Z_Flag_Consorzio__c,
                        Z_Consorzio__c, Z_Stato_Fatt__c, Z_Sede_Principale__c, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,
                        Z_Descrizione_Nazione__c, Phone, Website, Fax, Z_Posta_Elettronica__c,
                        Z_Codice_Servizi__c, Z_Classe_MyHome__c, Z_Macrocategoria__c, NumberOfEmployees, Description, CreatedById, LastModifiedById, Z_Frequentazione_GG__c,
                        Z_CAP_Sede_Legale__c, Z_Indirizzo_sede_legale__c, Z_Localita_sede_legale__c, Z_Provincia_sede_legale__c, Z_Telefono_2__c,
                        Z_Numero_Sedi__c, Z_Numero_sedi_Non_Attive__c, Z_Partita_IVA_sede_legale__c, Z_Ragione_Sociale_sede_legale__c,
                        Z_Macrocategoria_BT__c, Z_Macrocategoria_LG__c, Z_Macrocategoria_CM__c, Z_Macrocategoria_ZUC__c,
                        Z_Macrocategoria_MSE__c, Z_Categoria_BT__c, Z_Categoria_LG__c, Z_Categoria_CM__c, Z_Categoria_ZUC__c, Z_Categoria_MSE__c,
                        ADSF__HouseNumber__c, Z_Account_Led__c, ADSF__BillingValidated__c, ADSF__Validation_Status__c,
                        Z_PA__c, Z_Data_Avvio_SFE__c
                FROM    Account
                WHERE   id=:idAccount];
        
        if(acc.ADSF__BillingValidated__c) {
            ADSF_Validated = true;
        } else {
            ADSF_Validated = false;
        }
        
        ADSF_Status = acc.ADSF__Validation_Status__c;   
        if(acc.Z_Riferimento_Codifica__c != null){
            uRifCod = [SELECT   Id, Name
                        FROM    User
                        WHERE   Id = :acc.Z_Riferimento_Codifica__c];
        }
            
        if(acc.OwnerId != null){
            uOwner = [SELECT    Id, Name
                        FROM    User
                        WHERE   Id = :acc.OwnerId];
        }
            
        if(acc.Z_Gruppo__c != null) {
            accAppGruppo = [SELECT  Id, Name
                            FROM    Account
                            WHERE   Id = :acc.Z_Gruppo__c];
        }
            
        if(acc.Z_Consorzio__c != null) {
            accAppCons = [SELECT    Id, Name
                            FROM    Account
                            WHERE   Id = :acc.Z_Consorzio__c];
        }
            
        if(acc.Z_Descrizione_Nazione__c != null) {
            //04/03/2011:ABorsani: aggiunto campo Z_Codice__c
            descNaz = [SELECT   Id, Name, Z_Codice__c
                        FROM    Z_Nazione__c
                        WHERE   Id = :acc.Z_Descrizione_Nazione__c];
        }
            
        indLoca = acc.BillingCity + ',' + acc.BillingState + ' ' + acc.BillingPostalCode;
        String prov = '%-'+acc.BillingState;
        accTerritory = PrintAccountWEA.getAccTerrName(acc, descNaz);
        
        if(acc.CreatedById != null) {
            uCreatedBy = [SELECT    Id, Name
                            FROM    User
                            WHERE   Id = :acc.CreatedById];
        }
            
        if(acc.LastModifiedById != null) {
            uLastModify = [SELECT   Id, Name
                            FROM    User
                            WHERE   Id = :acc.LastModifiedById];
        }
        
        // Ricavo la lista dei nominativi e le mansioni, copio il tutto nella classe nominativo che poi leggo sulla pagina apex
        //if(acc.Z_IDCliente__c != '9999-000') {
            nom = new List<nominativo>();
            nomList = [SELECT   Id, Name, AccountId, Z_Qualifica_Contatto__c, Z_Nominativo_Principale__c, Z_Telefono__c, Email,
                                Z_GG_Metel__c, Z_Codice_Servizi_Contatto__c
                        FROM    Contact
                        WHERE   AccountId=:acc.Id];
        
            for(Contact c : nomList){
                
                String mans;
                if(c.Z_Qualifica_Contatto__c != null) {
                    mansione = [Select Id, Name from Z_Qualifica_Contatto__c where Id=:c.Z_Qualifica_Contatto__c limit 1];
                    mans = mansione.Name;
                }
                nom.add(new nominativo(c.Name,mans,c.Z_Nominativo_Principale__c,(String)c.Z_Telefono__c,(String)c.Email,c.Z_GG_Metel__c,c.Z_Codice_Servizi_Contatto__c));
            }
        //}
        
        // Riporto i Codici Esic
        codSic = new List<codCliBicEsic>();
        codCliEsicList = [Select CreatedDate, LastModifiedDate, Z_Codice_Cliente_Bic__c, Z_Codice_Cliente_Esic__c, Z_Flag_Obsoleto_Esic__c 
                          from Z_Codice_Cliente_Bic_Esic__c where Id_Account__c=:acc.Id and isDeleted = false];
        for(Z_Codice_Cliente_Bic_Esic__c cEsic : codCliEsicList)
        {
            String dataUltimaMod;
            String dataCreazione;
            Date dtUltimaMod = cEsic.LastModifiedDate.Date();
            Date dtCreazione = cEsic.CreatedDate.Date();
            if(dtUltimaMod != null) dataUltimaMod = cEsic.LastModifiedDate.Date().format();
            if(dtCreazione != null) dataCreazione = cEsic.CreatedDate.Date().format();
            codSic.add(new codCliBicEsic(cEsic.Z_Codice_Cliente_Bic__c,cEsic.Z_Codice_Cliente_Esic__c,cEsic.Z_Flag_Obsoleto_Esic__c,dataUltimaMod,dataCreazione));
        }

    
    // Inserisco data di stampa e utente        
    dateNow=datetime.now().format('dd/MM/yyyy');        
    uPrint = [select Id, Name from User where Id = :UserInfo.getUserId()];
    
    /*
    // Inserisco il LOGO BT
    Server__c serv=Server__c.getInstance();  
    logoBTPath=serv.url__c+'/servlet/servlet.ImageServer?id=015M00000004mKp&oid=00DM0000000Cpbb'; // 01520000000iQSc&oid=00D200000008wjX';
    system.debug('$$$ logoBTPath '+logoBTPath);  // per quality usare: 00DM00000008fn2
    */
    
    // AFranzini: 08.03.2012 - Inserisco il LOGO BT   
    PDFImages__c imgCustSett = PDFImages__c.getInstance();
    logoBTPath=imgCustSett.logoBT__c;
                
    } 
        
    public class nominativo{
        
        public String nome {get;set;}
        public String mansione {get;set;}
        public Boolean nomPrinc {get;set;}
        public String telefono {get;set;}
        public String postaElettr {get;set;}
        public Boolean ggMetel {get;set;}
        public String codNom {get;set;}
        
        public nominativo(String nome,String mansione,Boolean nomPrinc,String telefono,String postaElettr,Boolean ggMetel,String codNom){
        
            this.nome = nome;
            this.mansione = mansione;
            this.nomPrinc = nomPrinc;
            this.telefono = telefono;
            this.postaElettr = postaElettr;
            this.ggMetel = ggMetel;
            this.codNom = codNom;
        
        }      
    }  
    
    public class codCliBicEsic{
    
        public String codBic {get;set;}
        public String codEsic {get;set;}
        public Boolean flagObsoleto {get;set;}
        public String dtUltimaMod {get;set;}
        public String dtCreazione {get;set;}

        public codCliBicEsic(String codBic,String codEsic,Boolean flagObsoleto,String dtUltimaMod,String dtCreazione) {
        
            this.codBic = codBic;
            this.codEsic = codEsic;
            this.flagObsoleto = flagObsoleto;
            this.dtUltimaMod = dtUltimaMod;
            this.dtCreazione = dtCreazione;

        }
    
    }
  

}