/**
 * Test classes:    Test_Print
 */
public class PrintAccountCompleta {

    public Account acc {get;set;}
    public Z_Qualifica_Contatto__c mansione {get;set;}
    //public Z_Marchio__c marchio {get;set;}    /*Dario Buitta 2023-09-19 Pulizia
    public User membro {get;set;}
    public User titPrev {get;set;}
    public User aliasPrg {get;set;}
    public User venditoreAss {get;set;}
    public Z_Progetto__c progName {get;set;}

    public List<nominativo> nom {get;set;}
    public List<codCliBicEsic> codSic {get;set;}
    //public List<marchi> mar {get;set;} //AF - 10.05.2013
    public List<teamMember> tMem {get;set;}
    public List<impianti> imp {get;set;}
    public List<trattative> tratt {get;set;}
    public List<preventivi> prev {get;set;}
    public List<progetti> prog {get;set;}
    public List<progCoinvolti> progCoinv {get;set;}
    
    List<Contact> nomList = new List<Contact>(); 
    List<Z_Codice_Cliente_Bic_Esic__c> codCliEsicList = new List<Z_Codice_Cliente_Bic_Esic__c>(); 
    //List<Z_Marchio_Account__c> marList = new List<Z_Marchio_Account__c>(); //AF - 10.05.2013
    List<AccountTeamMember> tMemList = new List<AccountTeamMember>(); 
    List<Asset> impList = new List<Asset>(); 
    List<Opportunity> trattList = new List<Opportunity>(); 
    List<Z_Preventivo_Testata__c> prevList = new List<Z_Preventivo_Testata__c>(); 
    List<Z_Progetto__c> progList = new List<Z_Progetto__c>(); 
    List<Z_Clienti_Coinvolti__c> progCoinvList = new List<Z_Clienti_Coinvolti__c>(); 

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
    public String idAcc; 
    //public Boolean pMarchi {get;set;} //AF - 10.05.2013
    public Boolean pTeamCli {get;set;}
    public Boolean pImpianti {get;set;}
    public Boolean pTrattative {get;set;}
    public Boolean pPreventivi {get;set;}
    public Boolean pProgetti {get;set;}
    public Boolean pProgCliCoinv {get;set;}
    public Boolean pPotenz {get;set;}
    public String logoBTPath {get;set;}
    public Boolean ADSF_Validated {get;set;}
    public String ADSF_Status {get;set;}
      
    public PrintAccountCompleta(ApexPages.StandardController ctrl)
    {
        idAcc = apexpages.currentpage().getparameters().get('idAccount');
        system.debug('$$$-'+idAcc+' - '+ctrl.getId());
        //pMarchi = false; //AF - 10.05.2013
        pTeamCli = false;
        pImpianti = false;
        pTrattative = false;
        pPreventivi = false;
        pProgetti = false;
        pProgCliCoinv = false;
        pPotenz = false;
        
        Map<String, String> mapParams = apexPages.currentPage().getParameters();
        
        //if(mapParams.get('pMarchi') != null) //AF - 10.05.2013
        //    pMarchi = Boolean.valueOf(mapParams.get('pMarchi'));
        if(mapParams.get('pTeamCli') != null) {
            pTeamCli = Boolean.valueOf(mapParams.get('pTeamCli'));
        }
        
        if(mapParams.get('pImpianti') != null) {
            pImpianti = Boolean.valueOf(mapParams.get('pImpianti'));
        }
        
        if(mapParams.get('pTrattative') != null) {
            pTrattative = Boolean.valueOf(mapParams.get('pTrattative'));
        }
        
        if(mapParams.get('pPreventivi') != null) {
            pPreventivi = Boolean.valueOf(mapParams.get('pPreventivi'));
        }
        
        if(mapParams.get('pProgetti') != null) {
            pProgetti = Boolean.valueOf(mapParams.get('pProgetti'));
        }
        
        if(mapParams.get('pProgCliCoinv') != null) {
            pProgCliCoinv = Boolean.valueOf(mapParams.get('pProgCliCoinv'));
        }
        
        if(mapParams.get('pPotenz') != null) {
            pPotenz = Boolean.valueOf(mapParams.get('pPotenz'));
        }
            
        dateNow=datetime.now().format('dd/MM/yyyy');
        acc = [SELECT Id, OwnerId, Name, Z_Stato_Cliente__c, Z_IDCliente__c, Z_Riferimento_Codifica__c, Z_Rifiuta_Dati_Sell_Out__c,
                     // Roberto 14/10/2016 Z_Cliente_Seguito__c,
                     // Roberto 16/05/2017 per dismissione campi Z_Coordinate_Geografiche_X__c, Z_Coordinate_Geografiche_Y__c,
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
                FROM Account
                WHERE id=:idAcc];
        
        if(acc.ADSF__BillingValidated__c) {
            ADSF_Validated = true;
        } else {
            ADSF_Validated = false;
        }
        
        ADSF_Status = acc.ADSF__Validation_Status__c;
        if(acc.Z_Riferimento_Codifica__c != null) 
            uRifCod=[Select Id, Name from User where Id = :acc.Z_Riferimento_Codifica__c];
            
        if(acc.OwnerId != null)
            uOwner=[Select Id, Name from User where Id = :acc.OwnerId];
            
        if(acc.Z_Gruppo__c != null)
            accAppGruppo=[Select Id, Name from Account where Id = :acc.Z_Gruppo__c];
            
        if(acc.Z_Consorzio__c != null)
            accAppCons=[Select Id, Name from Account where Id = :acc.Z_Consorzio__c];
            
        if(acc.Z_Descrizione_Nazione__c != null)
            //04/03/2011:ABorsani: aggiunto campo Z_Codice__c
            descNaz=[Select Id, Name, Z_Codice__c from Z_Nazione__c where Id = :acc.Z_Descrizione_Nazione__c];

        indLoca = acc.BillingCity + ',' + acc.BillingState + ' ' + acc.BillingPostalCode;
        String prov = '%-'+acc.BillingState;
        accTerritory = PrintAccountWEA.getAccTerrName(acc, descNaz);
                 
        if(acc.CreatedById != null) 
            uCreatedBy=[Select Id, Name from User where Id = :acc.CreatedById];
            
        if(acc.LastModifiedById != null) 
            uLastModify=[Select Id, Name from User where Id = :acc.LastModifiedById];

        // Ricavo la lista dei nominativi e le mansioni, copio il tutto nella classe nominativo che poi leggo sulla pagina apex
        nom = new List<nominativo>();
        nomList=[Select Id, Name, AccountId, Z_Qualifica_Contatto__c, Z_Nominativo_Principale__c, Z_Telefono__c, Email,
                    Z_GG_Metel__c, Z_Codice_Servizi_Contatto__c from Contact where AccountId=:acc.Id and isDeleted = false];
        for(Contact c : nomList)
        {
            String mans;
            if(c.Z_Qualifica_Contatto__c != null) {
                mansione = [Select Id, Name from Z_Qualifica_Contatto__c where Id=:c.Z_Qualifica_Contatto__c limit 1];
                mans = mansione.Name;
            }
            nom.add(new nominativo(c.Name,mans,c.Z_Nominativo_Principale__c,(String)c.Z_Telefono__c,(String)c.Email,c.Z_GG_Metel__c,c.Z_Codice_Servizi_Contatto__c));
        }
        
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

        // *** Aggiungo gli elenchi correlati selezionabili in aggiunta alla Stampa Base ***

        // Riporto i Marchi
        /* //AF - 10.05.2013
        mar = new List<marchi>();
        marList = [Select Z_Categoria__c, Z_Codice_Importanza__c, Z_Macrocategoria__c, Z_Marchio__c from Z_Marchio_Account__c
                   where Z_Id_Account__c=:acc.Id and isDeleted = false];
        for(Z_Marchio_Account__c ma : marList)
        {
            marchio = [Select Id, Name from Z_Marchio__c where Id=:ma.Z_Marchio__c];
            mar.add(new marchi(marchio.Name, ma.Z_Macrocategoria__c, ma.Z_Categoria__c, ma.Z_Codice_Importanza__c));
        }
        */
        
        // Riporto i TeamMember
        tMem = new List<teamMember>();
        tMemList = [Select AccountId, TeamMemberRole, UserId from AccountTeamMember where AccountId=:acc.Id and isDeleted = false];
        for(AccountTeamMember tm: tMemList)
        {
            membro = [Select Id, Name from User where Id=:tm.UserId];
            tMem.add(new teamMember(membro.Name,tm.TeamMemberRole));
        }
    
        // Riporto gli Impianti (Asset)
        imp = new List<impianti>();
        impList = [Select AccountId, InstallDate, Name, Status, Z_Cod_Impianto__c, Z_Codice_Impianto__c, Z_Codice_Servizi__c, Z_TeleAssistenza__c, Z_TeleGestione__c, Z_Type__c 
                   from Asset where AccountId=:acc.Id and isDeleted = false];
        for(Asset ass: impList)
        {
            String dataInstallaz;
            Date dtInstallaz = ass.InstallDate;
            if(dtInstallaz != null) dataInstallaz = ass.InstallDate.format();
            imp.add(new impianti(ass.Name,ass.Z_Cod_Impianto__c,dataInstallaz,ass.Status,ass.Z_Codice_Servizi__c,ass.Z_TeleAssistenza__c,ass.Z_TeleGestione__c,ass.Z_Type__c));
        }
        
        // Riporto le Trattative (Opportunity)
        tratt = new List<trattative>();
        trattList = [Select CloseDate, Name, StageName, Z_Fatturato_Effettivo__c from Opportunity where AccountId=:acc.Id and isDeleted = false];
        for(Opportunity opp: trattList)
        {
            String dataChiusura;
            Date dtChiusura = opp.CloseDate;
            if(dtChiusura != null) dataChiusura = opp.CloseDate.format();
            tratt.add(new trattative(opp.Name,opp.StageName,opp.Z_Fatturato_Effettivo__c,dataChiusura));
        }
        
        // Riporto i Preventivi
        prev = new List<preventivi>();
        prevList = [Select Name, OwnerId, Z_Cod_Cliente__c, Z_Data_Prev__c, Z_Descr_Prev__c, Z_Rag_Soc_Tipre__c, Z_Totale__c 
                    from Z_Preventivo_Testata__c where Z_Account__c=:acc.Id and isDeleted = false];
        for(Z_Preventivo_Testata__c prv: prevList)
        {
            String dataPrev;
            Date dtPrev = prv.Z_Data_Prev__c;
            if(dtPrev != null) dataPrev = prv.Z_Data_Prev__c.format();
            titPrev = [Select Id, Name, FirstName, LastName from User where Id=:prv.OwnerId];    
            prev.add(new preventivi(prv.Name,titPrev.LastName,titPrev.FirstName,dataPrev,prv.Z_Descr_Prev__c,prv.Z_Cod_Cliente__c,prv.Z_Rag_Soc_Tipre__c,prv.Z_Totale__c));
        }
        
        // Riporto i Progetti
        prog = new List<progetti>();
        progList = [Select Name, OwnerId, Z_Chiusura_Prevista_Progetto__c, Z_citta__c, Z_Completamento_Lavoro__c, Z_Provincia__c, Z_Tipo_di_Opportunita__c, Z_Totale_Potenziale_Gruppo__c 
                    from Z_Progetto__c where Z_Account__c=:acc.Id and isDeleted = false];
                    system.debug('ALB-Prg-'+progList );

        for(Z_Progetto__c prg: progList)
        {
            aliasPrg = [Select Id, Name, alias from User where Id=:prg.OwnerId];
            String dataChPrg;
            Date dtChiusura = prg.Z_Chiusura_Prevista_Progetto__c;
            if(dtChiusura != null) dataChPrg = prg.Z_Chiusura_Prevista_Progetto__c.format();
            prog.add(new progetti(prg.Name,prg.Z_Tipo_di_Opportunita__c,aliasPrg.alias,prg.Z_citta__c,prg.Z_Provincia__c,prg.Z_Totale_Potenziale_Gruppo__c,dataChPrg,prg.Z_Completamento_Lavoro__c));
        }
        
        // Riporto i Progetti come Clienti Coinvolti
        progCoinv = new List<progCoinvolti>();
        progCoinvList = [Select Name, Z_Region__c, Z_Ruolo_Cliente__c, Z_Utente__c, Z_Progetto__c from Z_Clienti_Coinvolti__c where Z_Account__c=:acc.Id and isDeleted = false];
        for(Z_Clienti_Coinvolti__c prgC: progCoinvList)
        {
            progName = [Select Name from Z_Progetto__c where Id=:prgC.Z_Progetto__c];
            venditoreAss = [Select Id, Name from User where Id=:prgC.Z_Utente__c];
            progCoinv.add(new progCoinvolti(progName.Name,prgC.Z_Ruolo_Cliente__c,venditoreAss.Name,prgC.Z_Region__c));
        }
        
        // *** Fine Elenchi Correlati ***
    
        // Inserisco data di stampa e utente        
        dateNow=datetime.now().format('dd/MM/yyyy');        
        uPrint = [select Id, Name from User where Id = :UserInfo.getUserId()];
        
        /*
        // Inserisco il LOGO BT    
        Server__c serv=Server__c.getInstance();  
        logoBTPath=serv.url__c+'/servlet/servlet.ImageServer?id=015M00000004mKp&oid=00DM0000000Cpbb';  
        //logoBTPath=serv.url__c+'/servlet/servlet.ImageServer?id=01520000000iQSc&oid=00D200000008wjX';    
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
  
    /* //AF - 10.05.2013
    public class marchi{
    
        public String marchio {get;set;}
        public String macrocategoria {get;set;}
        public String categoria {get;set;}
        public String codImportanza {get;set;}

        public marchi(String marchio,String macrocategoria,String categoria,String codImportanza) {
        
            this.marchio = marchio;
            this.macrocategoria = macrocategoria;
            this.categoria = categoria;
            this.codImportanza = codImportanza;
        }
    
    }
    */
    
    public class teamMember{
    
        public String membro {get;set;}
        public String ruolo {get;set;}

        public teamMember(String membro,String ruolo) {
        
            this.membro = membro;
            this.ruolo = ruolo;

        }
    
    }

    public class impianti{

        public String nome {get;set;}
        public String codice {get;set;}
        public String dtInstallazione {get;set;}
        public String stato {get;set;}
        public String codServizi {get;set;}
        public Boolean teleassistenza {get;set;}
        public Boolean telegestione {get;set;}
        public String tipo {get;set;}

        public impianti(String nome, String codice, String dtInstallazione, String stato, String codServizi, Boolean teleassistenza, Boolean telegestione, String tipo) {
        
            this.nome = nome;
            this.codice = codice;
            this.dtInstallazione = dtInstallazione;
            this.stato = stato;
            this.codServizi = codServizi;
            this.teleassistenza = teleassistenza;
            this.telegestione = telegestione;
            this.tipo = tipo;
        
        }

    }

    public class trattative{
    
        public String nome {get;set;}
        public String fase {get;set;}
        public Decimal fattEff {get;set;}
        public String dtChiusura {get;set;}
    
        public trattative(String nome, String fase, Decimal fattEff, String dtChiusura) {
        
            this.nome = nome;
            this.fase = fase;
            this.fattEff = fattEff;
            this.dtChiusura = dtChiusura; 
        
        }
    
    }

    public class preventivi{
    
        public String codPrev {get;set;}
        public String cognTit {get;set;}
        public String nomeTit {get;set;}
        public String dtPrev {get;set;}
        public String descr {get;set;}
        public String cliCode {get;set;}
        public String ragSoc {get;set;}
        public Decimal totPrev {get;set;}
        
        public preventivi(String codPrev,String cognTit,String nomeTit,String dtPrev,String descr,String cliCode,String ragSoc,Decimal totPrev) {
        
            this.codPrev = codPrev;
            this.cognTit = cognTit;
            this.nomeTit = nomeTit;
            this.dtPrev = dtPrev;
            this.descr = descr;
            this.cliCode = cliCode;
            this.ragSoc = ragSoc;
            this.totPrev = totPrev;
        
        }
    }
    
    public class progetti{
    
        public String nome {get;set;}
        public String tipo {get;set;}
        public String alias {get;set;}
        public String city {get;set;}
        public String prov {get;set;}
        public Decimal totPot {get;set;}
        public String dtChiusura {get;set;}
        public String risul {get;set;}
    
        public progetti(String nome,String tipo,String alias,String city,String prov,Decimal totPot,String dtChiusura,String risul) {
        
            this.nome = nome;
            this.tipo = tipo;
            this.alias = alias;
            this.city = city;
            this.prov = prov;
            this.totPot = totPot;
            this.dtChiusura = dtChiusura;
            this.risul = risul;
        
        }
    
    }

    public class progCoinvolti{
    
        public String nome {get;set;}
        public String ruolo {get;set;}
        public String venditore {get;set;}
        public String region {get;set;}
        
        public progCoinvolti(String nome,String ruolo,String venditore,String region) {
        
            this.nome = nome;
            this.ruolo = ruolo;
            this.venditore = venditore;
            this.region = region;
        
        } 
    
    }

}