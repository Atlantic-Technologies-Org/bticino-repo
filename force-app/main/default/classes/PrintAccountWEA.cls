/**
*   Test classes: Test_Print
**/
public class PrintAccountWEA {

    public Account acc {get;set;}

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
    public Account accCorrA {get;set;}
    public User creatoDa {get;set;}
    public String logoBTPath {get;set;}
    
    List<Z_Codice_Cliente_Bic_Esic__c> codCliBicEsicList = new List<Z_Codice_Cliente_Bic_Esic__c>(); 
    List<Z_Destinazioni_Merce__c> dMerceList = new List<Z_Destinazioni_Merce__c>();
    List<Z_Macrofamiglia_Fatturata__c> macroFamTrattList = new List<Z_Macrofamiglia_Fatturata__c>();
    List<Z_Banca_Cliente_Fatturabile__c> bancaCliFattList = new List<Z_Banca_Cliente_Fatturabile__c>();
    List<Z_WEA_Documenti__c> ldocWEA = new List<Z_WEA_Documenti__c>();
    List<Note> noteMsgList = new List<Note>();
    List<Attachment> noteFileList = new List<Attachment>();
    
    public List<cliBicEsic> cliBE {get;set;}
    public List<destMerce> dMerce {get;set;}
    public List<macroFamTrattate> macroFamTratt {get;set;}
    public List<bancaCliFatturabile> bancaCliFatt {get;set;}
    public List<docWEA> ldocumWEA {get;set;}
    public List<noteWEA> noteMsg {get;set;}
    public Boolean ADSF_Validated {get;set;}
    public String ADSF_Status {get;set;}
        
    public PrintAccountWEA(ApexPages.StandardController ctrl)
    {
        // Ricavo i Dettagli del cliente
        //29/07/2022:ABorsani:removed fields Z_KYC_Appartenenza__c, FeedbackUfficioLegale__c for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
        acc=[SELECT Id, OwnerId, Name, Z_Stato_Cliente__c, Z_IDCliente__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c,
                    // Roberto 14/10/2016 Z_Cliente_Seguito__c,
                    // Roberto 15/05/2017 per dismissione campi Z_Coordinate_Geografiche_X__c, Z_Coordinate_Geografiche_Y__c,
                    //26/06/18 EScudo: Changed Z_Region__c with Z_MacroArea__c
                    Z_Canale_Territori__c, Z_MacroArea__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c, Z_Flag_Gruppo__c, Z_Gruppo__c, Z_Flag_Consorzio__c,
                    Z_Consorzio__c, Z_Stato_Fatt__c, Z_Sede_Principale__c, BillingCity, BillingCountry, BillingPostalCode, BillingState, BillingStreet,
                    Z_Descrizione_Nazione__c, Phone, Website, Fax, Z_Posta_Elettronica__c,
                    Z_Codice_Servizi__c, Z_Classe_MyHome__c, Z_Macrocategoria__c, NumberOfEmployees, Description, CreatedById, LastModifiedById,
                    Z_CdS__c, Z_Codice_listino_estero__c,Z_CAP_Sede_Legale__c, Z_Indirizzo_sede_legale__c, Z_Localita_sede_legale__c,
                    Z_Provincia_sede_legale__c, Z_Telefono_2__c, Z_Partita_IVA_sede_legale__c, Z_Ragione_Sociale_sede_legale__c,
                    Z_CAP_Fatturazione__c, Z_Indirizzo_Fatturazione__c, Z_Localita_Fatturazione__c,Z_Provincia_Fatturazione__c,
                    Z_Partita_IVA_Fatturazione__c, Z_Ragione_Sociale_Fatturazione__c, Z_Macrocategoria_BT__c, Z_Macrocategoria_LG__c, Z_Macrocategoria_CM__c,
                    Z_Macrocategoria_ZUC__c, Z_Macrocategoria_MSE__c, Z_Categoria_BT__c, Z_Categoria_LG__c, Z_Categoria_CM__c, Z_Categoria_ZUC__c, Z_Categoria_MSE__c,
                    ADSF__HouseNumber__c, Z_Account_Led__c, ADSF__BillingValidated__c, ADSF__Validation_Status__c,
                    Z_PA__c, Z_Data_Avvio_SFE__c,Z_KYC_Embargo__c,KYC_FatturatoPotenziale__c,
                    KYC_CorruptionCheck__c,EmailPecSdi__c,CodiceSDI__c //Z_KYC_Appartenenza__c,FeedbackUfficioLegale__c,
             FROM   Account
            WHERE   id=:ctrl.getId()];
             
             system.debug('$$$-'+acc);
        if(acc.ADSF__BillingValidated__c) {
            ADSF_Validated = true;
        } else {
            ADSF_Validated = false;
        }
        ADSF_Status = acc.ADSF__Validation_Status__c;     
        if(acc.OwnerId != null) {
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
        accTerritory = getAccTerrName(acc, descNaz);
              
        if(acc.CreatedById != null) 
            uCreatedBy=[SELECT  Id, Name
                        FROM    User
                        WHERE   Id = :acc.CreatedById];
            
        if(acc.LastModifiedById != null) {
            uLastModify = [SELECT   Id, Name
                            FROM    User
                            WHERE   Id = :acc.LastModifiedById];
        }
        
        // Ricavo i Codici Cliente BIC/ESIC
        cliBE = new List<cliBicEsic>();
        codCliBicEsicList = [Select Z_Flag_Obsoleto_Esic__c, Z_Codice_Cliente_Esic__c, Z_Codice_Cliente_Bic__c,
                                    Name, LastModifiedDate, Id_Account__c, Id, CreatedDate
                             FROM   Z_Codice_Cliente_Bic_Esic__c
                             WHERE  Id_Account__c = :acc.Id];
                             
        if(!codCliBicEsicList.isEmpty()) {
            for(Z_Codice_Cliente_Bic_Esic__c ccBE: codCliBicEsicList){
                
                String dataCreaz;
                Date dtCreaz = ccBE.CreatedDate.date();  
                if(dtCreaz != null) dataCreaz = ccBE.CreatedDate.date().format();
                
                String dataUltimaMod;
                Date dtUM = ccBE.CreatedDate.date();
                
                if(dtUM != null) dataUltimaMod = ccBE.CreatedDate.date().format(); 
                cliBE.add(
                        new cliBicEsic( ccBE.Z_Codice_Cliente_Bic__c,
                                        ccBE.Z_Codice_Cliente_Esic__c,
                                        ccBE.Z_Flag_Obsoleto_Esic__c,
                                        dataUltimaMod,
                                        dataCreaz)
                );
            }
        }
        
        // Ricavo le Destinazioni Merce da processare
        dMerce = new List<destMerce>();
        dMerceList  = [Select CreatedDate, Id, Name, Z_Codice_Cliente_eSIC_Diretto__c, Z_DM_Localita__c, Z_DM_Ragione_Sociale__c,
                       Z_DM_TIPO_CLIENTE__c, Z_Operazione_WEA__c, Z_Stato_DestMerce__c, Account__c, Z_DM_Cap__c, Z_DM_Indirizzo__c, Z_DM_Provincia__c,
                       Z_Codice_Cliente_eSIC_Centralizzato__c, Z_DM_Codice_NAD__c, Z_DM_NumeroCivico__c 
                       from Z_Destinazioni_Merce__c where Account__c = :acc.Id and Z_Stato_DestMerce__c = false Order By CreatedDate DESC];
                       
        if(dMerceList.size() > 0) {
            for(Z_Destinazioni_Merce__c dm: dMerceList)
            {
                String dataCreaz;
                Date dtCreaz = dm.CreatedDate.date();
                if(dtCreaz != null) dataCreaz = dm.CreatedDate.date().format();            
                dMerce.add(new destMerce(dm.Z_Stato_DestMerce__c,dataCreaz,dm.Z_Operazione_WEA__c,dm.Z_DM_TIPO_CLIENTE__c,dm.Z_DM_Ragione_Sociale__c,
                                         dm.Z_DM_Cap__c + ' - ' + dm.Z_DM_Localita__c + ' (' + dm.Z_DM_Provincia__c + ')' + ' - ' + dm.Z_DM_Indirizzo__c + ', ' + dm.Z_DM_NumeroCivico__c ,
                                         dm.Z_Codice_Cliente_eSIC_Diretto__c,
                                         dm.Z_Codice_Cliente_eSIC_Centralizzato__c,dm.Z_DM_Codice_NAD__c,dm.Name));     
            }
        }
        
        // Ricavo le Macrofamiglie Trattate da processare
        macroFamTratt = new List<macroFamTrattate>();
        macroFamTrattList = [Select CreatedDate, Id, Name, Z_Codice_Listino__c, Z_Declassificata__c, Z_Fatturazione_Centralizzata__c, Z_FTC_Assegnato__c,
                             Z_Macrofamiglia__c, Z_Sconto_Cassa__c, Z_Stato_MacroFam__c, Z_Condizioni_Pagamento__c, Z_FTC_Completo__c from Z_Macrofamiglia_Fatturata__c 
                             where Z_Account__c = :acc.Id and Z_Stato_MacroFam__c = false Order By CreatedDate DESC];

        if(macroFamTrattList.size() > 0) {
            for(Z_Macrofamiglia_Fatturata__c mt: macroFamTrattList)
            {           
                String dataCreaz;
                Date dtCreaz = mt.CreatedDate.date();
                if(dtCreaz != null) dataCreaz = mt.CreatedDate.date().format();
                /*if(mt.Z_FTC_Assegnato__c != null) {
                    User ftc = [Select Id, Name, Z_Cod_FTC_RM__c from User where Id=:mt.Z_FTC_Assegnato__c];
                    macroFamTratt.add(new macroFamTrattate(mt.Name,mt.Z_Condizioni_Pagamento__c,dataCreaz,mt.Z_Macrofamiglia__c,mt.Z_Fatturazione_Centralizzata__c,
                                                           ftc.Z_Cod_FTC_RM__c + ' - ' + ftc.Name,mt.Z_Codice_Listino__c,
                                                           mt.Z_Sconto_Cassa__c,mt.Z_Declassificata__c,mt.Z_FTC_Completo__c));
                } else {
                    macroFamTratt.add(new macroFamTrattate(mt.Name,mt.Z_Condizioni_Pagamento__c,dataCreaz,mt.Z_Macrofamiglia__c,mt.Z_Fatturazione_Centralizzata__c,
                                                           '',mt.Z_Codice_Listino__c,
                                                           mt.Z_Sconto_Cassa__c,mt.Z_Declassificata__c,mt.Z_FTC_Completo__c));
                
                }*/
                macroFamTratt.add(new macroFamTrattate(mt.Name,mt.Z_Condizioni_Pagamento__c,dataCreaz,mt.Z_Macrofamiglia__c,mt.Z_Fatturazione_Centralizzata__c,
                                                           mt.Z_FTC_Completo__c,mt.Z_Codice_Listino__c,
                                                           mt.Z_Sconto_Cassa__c,mt.Z_Declassificata__c,mt.Z_FTC_Completo__c));
            } 
        }
                
        // Ricavo la Banca Cliente Fatturabile da processare
        bancaCliFatt = new List<bancaCliFatturabile>();
        bancaCliFattList = [Select CreatedDate, Name, Z_ABI__c, Z_CAB__c, Z_CIN__c, Z_Codice_Paese__c, Z_IBAN__c, Z_Numero_Conto__c, Z_Stato_Banca__c, Z_ID_BA__c, Z_ABI_CAB__c 
           from Z_Banca_Cliente_Fatturabile__c where Z_Account__c = :acc.Id and Z_Stato_Banca__c = false Order By CreatedDate DESC];

        if(bancaCliFattList.size() > 0) {
            for(Z_Banca_Cliente_Fatturabile__c bf: bancaCliFattList)
            {
                String dataCreaz;
                Date dtCreaz = bf.CreatedDate.date();
                if(dtCreaz != null) dataCreaz = bf.CreatedDate.date().format();
                bancaCliFatt.add(new bancaCliFatturabile(bf.Name,bf.Z_Stato_Banca__c,dataCreaz,bf.Z_IBAN__c,bf.Z_Codice_Paese__c,
                                                         bf.Z_CIN__c,bf.Z_ABI__c,bf.Z_CAB__c,bf.Z_Numero_Conto__c,bf.Z_ID_BA__c,bf.Z_ABI_CAB__c));
            }
        }
        
        // Ricavo i Documenti WEA
        ldocumWEA = new List<docWEA>();
        ldocWEA = [SELECT Account__c,CreatedById,CreatedDate,Id,LastModifiedById,LastModifiedDate,Name,Z_ID_MF__c,Z_ID_DM__c,Z_ID_BA__c,Z_Tipo_Documenti__c,Z_Utente_Inseritore__c 
                     FROM Z_WEA_Documenti__c where Account__c = :acc.Id Order By Name];
        
        if(!ldocWEA.isEmpty()) {
            for(Z_WEA_Documenti__c doc: ldocWEA)
            {
                String dataCreaz;
                Date dtCreaz = doc.CreatedDate.date();
                if(dtCreaz != null) dataCreaz = doc.CreatedDate.date().format();
                
                // Recupero solo i Documenti che corrispondono a DM, MT o BA non processate
                Boolean statoDM = true;
                Boolean statoMT = true;
                Boolean statoBA = true;
                system.debug('BOBH2O - Z_ID_DM__C: ' + doc.Z_ID_DM__c );
                if(doc.Z_ID_DM__c != null && doc.Z_ID_DM__c != '') {
                    //Z_Destinazioni_Merce__c dm = [Select Id, Z_Stato_DestMerce__c From Z_Destinazioni_Merce__c Where Name = :doc.Z_ID_DM__c];
                    //if(dm.Z_Stato_DestMerce__c==false)    statoDM = false;
                
                    // La stringa potrebbe essere costituita da più ID DM 
                    Integer result = doc.Z_ID_DM__c.indexOf(';', 0);
                    if(result > 0) {
                        // Verifico che la stringa contenga almeno un ID DM tra quelli non processati
                        if(dMerceList.size() > 0) {
                            statoDM = false;
                            for(Z_Destinazioni_Merce__c dm : dMerceList) {
                                if(doc.Z_ID_DM__c.contains(dm.Name)) {
                                    statoDM = true;
                                }
                            }
                        } else statoDM = false;
                    } else { // Se la stringa contiene una sola DM          
                        Z_Destinazioni_Merce__c dm = [Select Id, Z_Stato_DestMerce__c From Z_Destinazioni_Merce__c Where Name = :doc.Z_ID_DM__c];
                        if(dm.Z_Stato_DestMerce__c==false) {
                            statoDM = false;
                        }
                    }
                
                }                
                if(doc.Z_ID_MF__c != null && doc.Z_ID_MF__c != '') {
                
                    // La stringa potrebbe essere costituita da più ID MF 
                    Integer result = doc.Z_ID_MF__c.indexOf(';', 0);
                    if(result > 0) {
                        // Verifico che la stringa contenga almeno un ID MF tra quelli non processati
                        if(macroFamTrattList.size() > 0) {
                            statoMT = false;
                            for(Z_Macrofamiglia_Fatturata__c m : macroFamTrattList) {
                                if(doc.Z_ID_MF__c.contains(m.Name)) {
                                    statoMT = true;
                                }
                            }
                        } else statoMT = false;
                    } else { // Se la stringa contiene una sola MF          
                        Z_Macrofamiglia_Fatturata__c mt = [Select Id, Z_Stato_MacroFam__c From Z_Macrofamiglia_Fatturata__c Where Name = :doc.Z_ID_MF__c];
                        if(mt.Z_Stato_MacroFam__c==false) {
                            statoMT = false;
                        }
                    }
                }
                if(doc.Z_ID_BA__c != null && doc.Z_ID_BA__c != '') {
                    //Z_Banca_Cliente_Fatturabile__c ba = [Select Id, Z_Stato_Banca__c From Z_Banca_Cliente_Fatturabile__c Where Z_ID_BA__c = :doc.Z_ID_BA__c];
                    //if(ba.Z_Stato_Banca__c==false)    statoBA = false;
                    
                    // La stringa potrebbe essere costituita da più ID BA 
                    Integer result = doc.Z_ID_BA__c.indexOf(';', 0);
                    if(result > 0) {
                        // Verifico che la stringa contenga almeno un ID BA tra quelli non processati
                        if(bancaCliFattList.size() > 0) {
                            statoBA = false;
                            for(Z_Banca_Cliente_Fatturabile__c ba : bancaCliFattList) {
                                if(doc.Z_ID_BA__c.contains(ba.Name)) {
                                    statoBA = true;
                                }
                            }
                        } else statoBA = false;
                    } else { // Se la stringa contiene una sola BA          
                        Z_Banca_Cliente_Fatturabile__c ba = [Select Id, Z_Stato_Banca__c From Z_Banca_Cliente_Fatturabile__c Where Z_ID_BA__c = :doc.Z_ID_BA__c];
                        if(ba.Z_Stato_Banca__c==false) {
                            statoBA = false;
                        }
                    }
                    
                }
                if(statoDM==false||statoMT==false||statoBA==false) {
                    
                    // Verifico che ci siano più ID DM, ID MF, ID BA e riporto in stampa solo la prima con i ... per motivi di spazio
                    String dm;
                    String mt;
                    String ba;
                    if(doc.Z_ID_DM__c != null && doc.Z_ID_DM__c != '') {
                        Integer result = doc.Z_ID_DM__c.indexOf(';', 0);                        
                        if(result > 0) {
                            dm = doc.Z_ID_DM__c.subString(0,result) + '...';
                        } else {
                            dm = doc.Z_ID_DM__c;
                        }
                    }
                    if(doc.Z_ID_MF__c != null && doc.Z_ID_MF__c != '') {
                        Integer result = doc.Z_ID_MF__c.indexOf(';', 0);                        
                        if(result > 0) {
                            mt = doc.Z_ID_MF__c.subString(0,result) + '...';
                        } else {
                            mt = doc.Z_ID_MF__c;
                        }
                    }
                    if(doc.Z_ID_BA__c != null && doc.Z_ID_BA__c != '') {
                        Integer result = doc.Z_ID_BA__c.indexOf(';', 0);                        
                        if(result > 0) {
                            ba = doc.Z_ID_BA__c.subString(0,result) + '...';
                        } else {
                            ba = doc.Z_ID_BA__c;
                        }
                    }
                    ldocumWEA.add(new docWEA(doc.Name,dm,mt,ba,doc.Z_Tipo_Documenti__c,doc.Z_Utente_Inseritore__c,dataCreaz));
                }
                
            }
        }
        
        // Ricavo le Note
        noteMsg = new List<noteWEA>();
        // 1.Note
        noteMsgList = [Select Body, CreatedById, CreatedDate, Id, LastModifiedDate, OwnerId, ParentId, SystemModstamp, Title from Note
                       where ParentId = :acc.Id and IsDeleted = false];
                       
        for(Note n: noteMsgList)
        {
            String dataMod;
            Date dtMod = n.LastModifiedDate.date();
            if(dtMod != null) dataMod = n.LastModifiedDate.date().format();
            accCorrA = [Select Name from Account where Id=:n.ParentId];
            creatoDa = [Select Name from User where Id=:n.CreatedById];
            noteMsg.add(new noteWEA('Nota',n.Title,accCorrA.Name,dataMod,creatoDa.Name));
        }
        // 2.File
        noteFileList = [Select CreatedById, CreatedDate, Id, LastModifiedDate, Name, ParentId from Attachment
                        where ParentId = :acc.Id and IsDeleted = false]; 

        for(Attachment a: noteFileList)
        {
            String dataMod;
            Date dtMod = a.LastModifiedDate.date();
            if(dtMod != null) dataMod = a.LastModifiedDate.date().format();
            accCorrA = [Select Name from Account where Id=:a.ParentId];
            creatoDa = [Select Name from User where Id=:a.CreatedById];
            noteMsg.add(new noteWEA('Allegato',a.Name,accCorrA.Name,dataMod,creatoDa.Name));
        }
              
        // Inserisco data di stampa e utente
        dateNow=datetime.now().format('dd/MM/yyyy');
        uPrint = [select Id, Name from User where Id = :UserInfo.getUserId()];
        
        /*
        // Inserisco il LOGO BT
        Server__c serv=Server__c.getInstance();
        logoBTPath=serv.url__c+'/servlet/servlet.ImageServer?id=01520000000iQSc&oid=00D200000008wjX'; 
        system.debug('$$$ logoBTPath '+logoBTPath);  // per quality usare: 00DM00000008fn2
        */
        
        // AFranzini: 08.03.2012 - Inserisco il LOGO BT   
        PDFImages__c imgCustSett = PDFImages__c.getInstance();
        logoBTPath=imgCustSett.logoBT__c;                
    }
    
    public static String getAccTerrName(Account acc, Z_Nazione__c descNaz) {
        
        String  prov = '%-' + acc.BillingState,
                accTerritory;
        
        if (acc.BillingState != null) {
            
            if (descNaz != null && descNaz.Z_Codice__c == 'IT') {
                
                //23/01/2023:ABorsani:replaced to manage DIY territory from results
                //accTerritory = [SELECT  Id, Name
                //                FROM    Territory2
                //                WHERE   Name like :prov].Name;
                boolean isDIY = acc.Z_MacroArea__c != null && acc.Z_MacroArea__c.startsWith(Cost.DIY_REGION_STARTS_WITH);
                
                accTerritory = '';
                for (Territory2 terr : [SELECT  Id, Name, DeveloperName
                                        FROM    Territory2
                                        WHERE   Name like :prov
                ]) {
                    if (isDIY && terr.DeveloperName.startsWith(Cost.DIY_REGION_STARTS_WITH)) {
                        accTerritory = acc.Name;
                        break;
                    } else {
                        if (!isDIY) {
                            accTerritory = acc.Name;
                            break;
                        }
                    }
                }
                //
            } else {
                //04/03/2011:ABorsani: aggiunta condizione per filtrare i territori esteri
                if (descNaz != null && descNaz.Z_Codice__c != 'IT') {
                    accTerritory = [SELECT  id, Name
                                    FROM    Territory2
                                    WHERE   Name like :Cost.regionEstero
                    ].Name;/*Migrazione Territory CHECK*/
                }
                //
            }
        
        }
        
        return accTerritory;
    }
    
    public class cliBicEsic {
        public String ccBIC {get;set;}
        public String ccESIC {get;set;}
        public Boolean flagObsoleto {get;set;}
        public String DtUltimaMod {get;set;}
        public String DtCreazione {get;set;}
        
        public cliBicEsic(String ccBIC,String ccESIC,Boolean flagObsoleto, String DtUltimaMod, String DtCreazione) {
            this.ccBIC = ccBIC;
            this.ccESIC = ccESIC;
            this.flagObsoleto = flagObsoleto;
            this.DtUltimaMod = DtUltimaMod;
            this.DtCreazione = DtCreazione;
        }
    }
    
    public class destMerce{        
        public Boolean Stato {get;set;}
        public String DtCreazione {get;set;}
        public String Operazione {get;set;}
        public String TipoCli {get;set;}
        public String RagSociale {get;set;}
        public String Localita {get;set;}
        public String CodEsicDir {get;set;}
        public String CodEsicCentr {get;set;}
        public String CodNad {get;set;}
        public String idDM {get;set;}
        
        public destMerce(Boolean Stato,String DtCreazione,String Operazione,String TipoCli,String RagSociale,String Localita,String CodEsicDir,String CodEsicCentr,String CodNad,String idDM) {
            this.Stato = Stato;
            this.DtCreazione = DtCreazione;
            this.Operazione = Operazione;
            this.TipoCli = TipoCli;
            this.RagSociale = RagSociale;
            this.Localita = Localita;
            this.CodEsicDir = CodEsicDir;
            this.CodEsicCentr = CodEsicCentr;
            this.CodNad = CodNad;
            this.idDM = idDM;
        }   
    }
    
    public class macroFamTrattate{
        public String Name {get;set;}
        public String CondPagamento {get;set;}
        public String DtCreazione {get;set;}
        public String MacroFam {get;set;}
        public Boolean FattCentr {get;set;}
        public String FtcAssegnato {get;set;}
        public String CodListino {get;set;}
        public Decimal ScontoCassa {get;set;}
        public Boolean Declassificata {get;set;}
        public String ftcCompleto {get;set;}

        public macroFamTrattate(String Name,String CondPagamento,String DtCreazione,String MacroFam,Boolean FattCentr,String FtcAssegnato,String CodListino,Decimal ScontoCassa,Boolean Declassificata, String ftcCompleto) {            
            this.Name = Name;
            this.CondPagamento = CondPagamento;
            this.DtCreazione = DtCreazione;
            this.MacroFam = MacroFam;
            this.FattCentr = FattCentr;
            this.FtcAssegnato = FtcAssegnato;
            this.CodListino = CodListino;
            this.ScontoCassa = ScontoCassa;
            this.Declassificata = Declassificata;
            this.ftcCompleto = ftcCompleto;
        }
    
    }
    
    public class bancaCliFatturabile{
        public String Name {get;set;}
        public Boolean Stato {get;set;}
        public String DtCreazione {get;set;}
        public String Iban {get;set;}
        public String CodPaese {get;set;}
        public String Cin {get;set;}
        public String Abi {get;set;}
        public String Cab {get;set;}
        public String NumCc {get;set;}
        public String idBa {get;set;}
        public String abiCab {get;set;}

        public bancaCliFatturabile(String Name,Boolean Stato,String DtCreazione,String Iban,String CodPaese,String Cin,String Abi,String Cab,String NumCc,String idBa,String abiCab){
            this.Name = Name;
            this.Stato = Stato;
            this.DtCreazione = DtCreazione;
            this.Iban = Iban;
            this.CodPaese = CodPaese;
            this.Cin = Cin;
            this.Abi = Abi;
            this.Cab = Cab;
            this.NumCc = NumCc;
            this.idBa = idBa;
            this.abiCab = abiCab;
        }      
    }
    
    public class docWEA{
    
        public String nome {get;set;}
        public String iddm {get;set;}
        public String idmf {get;set;}
        public String idba {get;set;}
        public String tipoDoc {get;set;}
        public String utente {get;set;}
        public String dtCreaz {get;set;}
        
        public docWEA(String nome,String iddm,String idmf,String idba,String tipoDoc,String utente,String dtCreaz) {
        
            this.nome = nome;
            this.iddm = iddm;
            this.idmf = idmf;
            this.idba = idba;
            this.tipodoc = tipoDoc;
            this.utente = utente;
            this.dtCreaz = dtCreaz;
        
        }
        
    }
    
    public class noteWEA{
    
        public String tipo {get;set;}
        public String titolo {get;set;}
        public String correlatoA {get;set;}
        public String dtUltimaMod {get;set;}
        public String creatoDa {get;set;}
        
        public noteWEA(String tipo,String titolo,String correlatoA,String dtUltimaMod,String creatoDa) {
        
            this.tipo = tipo;
            this.titolo = titolo;
            this.correlatoA = correlatoA;
            this.dtUltimaMod = dtUltimaMod;
            this.creatoDa = creatoDa;
        
        }
        
    }

}