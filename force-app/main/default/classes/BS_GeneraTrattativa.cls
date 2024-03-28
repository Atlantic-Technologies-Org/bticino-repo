/**
*   Test classes: TEST_BS_GenereTrattativa
**/
public class BS_GeneraTrattativa {

    //21/02/2022:ABorsani:added for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
    static String className = BS_GeneraTrattativa.class.getName();
    //
    
    //BICSWT-958
    @AuraEnabled
    public static Boolean verifyUserAccess(Id recordId){
        UserRecordAccess UserRecordAccess = [SELECT RecordId, HasEditAccess FROM UserRecordAccess WHERE UserId = :UserInfo.getUserId() AND RecordId = :recordId LIMIT 1];

        return UserRecordAccess.HasEditAccess?true:false;
    }

    //prima query per verificare se è possibile creare delle trattative per il cliente legato all'opportunità (no macrocategoria GG, RIV)
    @AuraEnabled
    public static Opportunity verifyIsAccountEnabled(Id recordId) {
        Opportunity opty = [SELECT Name, ProdottiNonAttivi__c, Id,StageName, Abilitazione_Canale__c,BloccoCreazioneTrattativa__c /*BICSWITCHON aggiungere HW Vendita_Diretta__c,*/, Area__c, Account.Z_Partita_IVA__c, Account.Z_MacroCat__c, Account.Z_Stato_Fatt__c, Account.Z_Macrocategoria__c, AccountId, Account.Z_Sconto_Merce__c,Z_IdProg__c, RecordTypeName__c/*BICSWITCHON POC3 */,RecordTypeDevName__c, Periodo_di_competenza_dal__c,Periodo_di_competenza_al__c,CloseDate,Campagna_promozionale__c,Campagna_promozionale__r.Z_Tipo_Promozione__c, QtaKitTemplateTO__c, PromoFissaCampagna__c/*BICSWITCHON POC4 Promo*/,Z_GGRiferimento__c, Stato__c FROM Opportunity WHERE Id = :recordId LIMIT 1];
        return opty;
    }

    @AuraEnabled
    public static Account recuperaAccount(Id idAccount, String modRecupero) {

        Account returnAccount = new Account();
        if (String.isBlank(modRecupero) || modRecupero == 'NC') {
            returnAccount = [SELECT Name, Id, Z_Sede_MO__c,Z_Sconto_Merce__c/*BICSWITCHON*/ FROM Account WHERE Id = :idAccount LIMIT 1];
        } else if (modRecupero == 'MO') {
            Account acc = [SELECT Name, Id, Z_Sede_MO__c,Z_Sconto_Merce__c/*BICSWITCHON*/ FROM Account WHERE Id = :idAccount LIMIT 1];
            if (acc != null && acc.Z_Sede_MO__c != null) {
                returnAccount = [SELECT Name, Id,Z_Sconto_Merce__c/*BICSWITCHON*/ FROM Account WHERE Id = :acc.Z_Sede_MO__c LIMIT 1];
            }
            //BICSWITCHON
        }else if(modRecupero.startsWith('MR0')){
            Account acc = [SELECT Name, Id,Z_Sconto_Merce__c/*BICSWITCHON*/, Z_Flag_SedeOmaggio__c,Z_Sede_MO__c,Z_Sede_MO__r.Name,Z_Sede_MO__r.Z_Sconto_Merce__c, sede_invio_NC__c,Sede_NC__c,Sede_NC__r.Name,Sede_NC__r.Z_Sconto_Merce__c, sede_invio_extrasconto__c, Sede_extrasconto__c,Sede_extrasconto__r.Name,Sede_extrasconto__r.Z_Sconto_Merce__c FROM Account WHERE Id = :idAccount LIMIT 1];
            if (acc != null && acc.Z_Flag_SedeOmaggio__c == false && modRecupero == 'MR01') {
                returnAccount = new Account(Id = acc.Z_Sede_MO__c, Name = acc.Z_Sede_MO__r.Name,Z_Sconto_Merce__c = acc.Z_Sede_MO__r.Z_Sconto_Merce__c);
            }else  if (acc != null && acc.sede_invio_NC__c == false && modRecupero == 'MR02') {
                returnAccount = new Account(Id = acc.Sede_NC__c, Name = acc.Sede_NC__r.Name,Z_Sconto_Merce__c = acc.Sede_NC__r.Z_Sconto_Merce__c);
            }else if (acc != null && acc.sede_invio_extrasconto__c == false && modRecupero == 'MR04') {
                returnAccount = new Account(Id = acc.Sede_extrasconto__c, Name = acc.Sede_extrasconto__r.Name,Z_Sconto_Merce__c = acc.Sede_extrasconto__r.Z_Sconto_Merce__c);
            }else{
                returnAccount = acc;
            }
        }

        return returnAccount;
    }

    @AuraEnabled
    public static String retrieveTrattativaFromProduct(Id productId) {
        Product2 prod = [select Z_MDN__c from Product2 where Id = :productId];
       // System.debug('Product id ' + productId);
        //BICSWITCHON miglioramento recupero tipo trattativa, recupero quelle presenti nel global value

        Map<String, String> describeTipoTrattativeMap = new Map<String, String> ();
        List<Schema.PicklistEntry> plett = Trattativa__c.Tipo_Trattativa__c.getDescribe().getPicklistValues();
        String returnValues = '';
        for (Schema.PicklistEntry f : plett) {
            String tipoTrattativa = f.getValue();
           // System.debug('prod MDN ' + prod.Z_MDN__c);
           // System.debug('retrievetratt tipoTrattativa ' + tipoTrattativa);

            if (String.isNotBlank(prod.Z_MDN__c) && prod.Z_MDN__c.contains(tipoTrattativa)) {
                returnValues += tipoTrattativa + ';';
            }
            //prod.Z_MDN__c

        }

        return returnValues;
    }


    //prima query per verificare se è possibile creare delle trattative per il cliente legato all'opportunità (no macrocategoria GG, RIV)
    public static Trattativa__c generaTrattativaCustom(Opportunity opty, RigaWrapper rigaWr, Map<Id, Account> accountsMap, String ExtId4GeneraTrattative, String articoloFamiglia, Boolean isTTGruppo, String idPromozione ) {

        String debugPrefix = '### '+className+'.generaTrattativaCustom ';
        
        Trattativa__c newTrat = new Trattativa__c();
       // System.debug('BS_GeneraTrattativa - generaTrattative: UK ' + ExtId4GeneraTrattative);
        newTrat.GeneratodaWizard__c = true;
        String descString = opty.Name;
        if (String.isNotBlank(rigaWr.ggId))
            descString += ' - ' + accountsMap.get(rigaWr.ggId).Name; //// BICSWITCHON ottimizzazione

        //MARINELLI BICSWT-1480 - TRATTATIVE - Generazione Trattativa Nome trattativa supera lunghezza campo di 120 Caratteri
        if(descString.length()>120){descString = descString.substring(0, 120);}

        newTrat.Descrizione__c = descString;
        if (String.isNotBlank(opty.Area__c) && (opty.Area__c.substring(0, 1)).equalsIgnoreCase('m')) {
            newTrat.Area_Competenza__c = opty.Area__c;
        }

        newTrat.GG_Punto_Vendita__c     = rigaWr.ggId;
        newTrat.Tipo_Trattativa__c      = rigaWr.tipoTrattativa;
        newTrat.Modalita_Recupero__c    = rigaWr.modalitaRecupero;
        newTrat.Fase__c                 = '03';
        newTrat.Sconto_Merce__c         = newTrat.Modalita_Recupero__c == 'MR01' && String.isNotBlank(rigaWr.ggId) && rigaWr.tipoTrattativa != '08'? accountsMap.get(rigaWr.ggId).Z_Sconto_Merce__c : false; // BICSWITCHON ottimizzazione
        newTrat.Cliente__c              = opty.AccountId;
        newTrat.Opportunita__c          = opty.Id;
        newTrat.Canale__c               = 'Sell out';
        
        if (isTTGruppo) {
            newTrat.ExtId4GeneraTrattative__c = ExtId4GeneraTrattative + '_' + rigaWr.scontoFinale;
        } else {
            newTrat.ExtId4GeneraTrattative__c = ExtId4GeneraTrattative;
        }

        newTrat.Periodo_Dal__c          = Date.today();
        newTrat.Periodo_Al__c           = Date.today().addDays(7);
        newTrat.Famiglia_Articolo__c    = articoloFamiglia;

        newTrat.Sede_Invio_MO_NC__c     = opty.AccountId;
        if (opty.Z_IdProg__c != null) {
            newTrat.Progetto__c = opty.Z_IdProg__c;
        }

        newTrat.Da_cumulare__c = (rigaWr.tipoTrattativa == '06' && articoloFamiglia == 'Famiglia')||(rigaWr.tipoTrattativa == '01' && (rigaWr.modalitaRecupero == 'MR02' || rigaWr.modalitaRecupero == 'MR01')) ? true : false; //BICSWITCHON 23/07/2020, predefeault true per 06 su famiglia
        
        if(idPromozione != null){
            newTrat.CampaignId__c = idPromozione;//BICSWITCHON POC4 Promozione
        }
        
        //29/05/2023:ABorsani:added for BICSW-1567 TRATTATIVA - Esportazione trattativa tipo 01 MR01 e MR05
        system.debug(debugPrefix+' newTrat '+newTrat);
        //
        return newTrat;
    }

    @AuraEnabled
    public static List<RigaWrapper> generaRighe(Id recordId) {
        List<OpportunityLineItem> oliList = [
                SELECT Id, Canale_di_Vendita__c/*BICSWITCHON aggiungere HW*/, Product2Id, Product2.Name, OliByPrev__c, PrezzoNetto__c, Quantity, NettoIQ__c, UnitPrice, ScontoBase__c, ScontoPromo__c, ScontoFinale__c, ScontoFidelizzazione__c, OLIcliente__c, ScontoExtra__c, MargineGG__c, Recupero__c, Promozione__c, RRScontoBase__c, RRScontoBasePromo__c, FasciaGG__c, ListinoGG__c, Opportunity.Z_GGRiferimento__c,Opportunity.PromoKitTemplateTO__c,Opportunity.RecordTypeName__c,Opportunity.RecordTypeDevName__c, Opportunity.Area__c, Opportunity.Z_IdProg__c, Opportunity.Campagna_promozionale__c, Opportunity.PromoFissaCampagna__c,/* BICSWITCHON aggiungere HW Opportunity.Vendita_Diretta__c,*/Opportunity.AccountId,Opportunity.Account.Z_Stato_Fatt__c, Opportunity.Account.Z_MacroCat__c,Opportunity.Codice_Opportunita__c, Product2.Z_Sconto_listino_GG__c, Product2.Z_Macrofamiglia__c, Product2.Z_Macrofamiglia__r.ProductCode, Product2.ProductCode, Product2.Recordtype.Name, Product2.Z_Gruppo__c,Product2.Z_Sottogruppo__c, Product2.Z_QMC__c, Product2.Z_Squadra__c, validVD__c,validHW__c /*BICSWITCHON aggiungere HW*/, ScontoVD1__c, ScontoVD2__c, ScontoVD3__c, OliType__c, Product2.Z_Sottogruppo__r.ProductCode, Product2.Z_Sottogruppo__r.Z_Sconto_listino_GG__c, UnitPriceOLI__c, Product2.MrAbilitate__c, Product2.Z_Sottogruppo__r.MrAbilitate__c, Product2.CompatibilitaSquadre__c, Product2.Z_Sottogruppo__r.CompatibilitaSquadre__c , ValoreVenduto__c, Opportunity.QtaKitTemplateTO__c, RigaMDNTO__c, QuantityMDNPromo__c, QuantityMDNKitOriginalPromo__c, opportunity.EscludiApprovazione__c, EscludiApprovazione__c /*BICSWITCH POC4 calcolo venduto*/
                FROM OpportunityLineItem
                WHERE OpportunityId = :recordId
                order by Product2.RecordType.Name asc
        ];
        List<String> idPrev = new List<String>();
        for(OpportunityLineItem oli : oliList){
            if(oli.OliByPrev__c != null) idPrev.addAll(oli.OliByPrev__c.split('-'));
        }
        Map<Id,Z_Offerta__c> mapPrev = new Map<Id,Z_Offerta__c>([SELECT Id, RecuperoGGCommerciale__c FROM Z_Offerta__c WHERE Id = :idPrev]);
        List<Map<String, String>> picklistTrattativa = picklistTrattativa();

        Map<String, String> tipiTrattativa = picklistTrattativa[0];
        Map<String, String> modalitaRecupero = picklistTrattativa[1];
        //system.debug('BS_GeneraTrattativa - generaRighe : tipiTrattativa ' + tipiTrattativa + ' modalitaRecupero ' + modalitaRecupero );

        List<RigaWrapper> rigaWrapperList = new List<RigaWrapper>();
        for (OpportunityLineItem oli : oliList) {
            //BICSWITCHON POC4 se l'opportunità è lavoro posso generare trattative solo sulle righe su cui non è già stato consumato tutto il netto iq
            if(!oli.Opportunity.RecordTypeDevName__c.contains('Lavoro') || (oli.Opportunity.RecordTypeDevName__c.contains('Lavoro') && (oli.ValoreVenduto__c==null || oli.ValoreVenduto__c < oli.NettoIQ__c ))){
                Map<String, String> modalitaRecupero4Product = new Map<String, String>();
               // System.debug('BS_GeneraTrattativa MR - oli.Product2.MrAbilitate__c ' + oli.Product2.MrAbilitate__c);
               // System.debug('BS_GeneraTrattativa MR - oli.Product2.Z_Sottogruppo__r.MrAbilitate__c ' + oli.Product2.Z_Sottogruppo__r.MrAbilitate__c);

                //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
                for(String mr : modalitaRecupero.keySet()){
                   // System.debug('BS_GeneraTrattativa MR - oli.mr ' + mr);
                    if((oli.Product2.MrAbilitate__c!=null && oli.Product2.MrAbilitate__c.contains(modalitaRecupero.get(mr))) || (oli.Product2.Z_Sottogruppo__r.MrAbilitate__c !=null && oli.Product2.Z_Sottogruppo__r.MrAbilitate__c.contains(modalitaRecupero.get(mr)))){
                        modalitaRecupero4Product.put(mr,modalitaRecupero.get(mr));
                    }
                }
               // System.debug('BS_GeneraTrattativa MR - modalitaRecupero4Product ' + modalitaRecupero4Product);
               // System.debug('BS_GeneraTrattativa MR - RecordTypeDevName__c ' + oli.Opportunity.RecordTypeDevName__c);
               // System.debug('BS_GeneraTrattativa MR - QuantityMDNPromo__c ' + oli.QuantityMDNPromo__c);
               // System.debug('BS_GeneraTrattativa MR - NettoIQ__c ' + oli.NettoIQ__c);
               // System.debug('BS_GeneraTrattativa MR - RigaMDNTO__c ' + oli.RigaMDNTO__c);
                //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
                //RigaWrapper rigaWr = new RigaWrapper(oli, tipiTrattativa, modalitaRecupero);
                if((oli.Opportunity.RecordTypeDevName__c.contains('Promo') && oli.QuantityMDNPromo__c>0 && oli.NettoIQ__c>0) || (oli.Opportunity.RecordTypeDevName__c.contains('Promo') && oli.RigaMDNTO__c==null) || !oli.Opportunity.RecordTypeDevName__c.contains('Promo') ){
                    
                    system.debug('### '+className+'.generaRighe oli.OliByPrev__c '+oli.OliByPrev__c);
                    RigaWrapper rigaWr = new RigaWrapper(oli, tipiTrattativa, modalitaRecupero, modalitaRecupero4Product);
                    //MRicotta QMC
                    if(oli.OliByPrev__c != null){
                        Decimal recGGComTmp = 0;
                        List<String> idsPrev = oli.OliByPrev__c.split('-');
                        for(String prevId : idsPrev){
                            recGGComTmp += mapPrev.get(prevId).RecuperoGGCommerciale__c;
                        }
                        rigaWr.recGGCom = recGGComTmp;
                    }
                    rigaWrapperList.add(rigaWr);
                   // System.debug('BS_GeneraTrattativa - generaRighe ' + rigaWr);
                }
            }
        }

        return rigaWrapperList;
    }


    public class RigaWrapper {
        @AuraEnabled public Id prodottoId { get; set; }
        @AuraEnabled public String prodottoName { get; set; }
        @AuraEnabled public String prodottoCodice { get; set; }
        @AuraEnabled public String prodottoCodiceSottoGruppo { get; set; }
        @AuraEnabled public String prodottoRTName { get; set; }
        @AuraEnabled public String prodottoSquadraId { get; set; }
        @AuraEnabled public String prodottoGruppoId { get; set; }
        @AuraEnabled public String prodottoSottoGruppoId { get; set; }
        @AuraEnabled public Id ggId { get; set; }
        @AuraEnabled public Id accountId { get; set; }
        @AuraEnabled public String ggName { get; set; }
        @AuraEnabled public Id promozioneId { get; set; }
        @AuraEnabled public Decimal qta { get; set; }
        @AuraEnabled public Decimal recGGCom { get; set; }
        @AuraEnabled public Decimal unitPrice { get; set; }
        @AuraEnabled public Decimal nettoIQ { get; set; }
        @AuraEnabled public Decimal recupero { get; set; }
        @AuraEnabled public Decimal scontoBase { get; set; }
        @AuraEnabled public Decimal scontoPromo { get; set; }
        @AuraEnabled public Decimal scontoFinale { get; set; }
        @AuraEnabled public Decimal scontoFidelizzazione { get; set; } /*BICSWITCHON POC3 fidelizzazione*/
        @AuraEnabled public Decimal scontoExtra { get; set; }
        @AuraEnabled public Decimal margineGG { get; set; }
        @AuraEnabled public Decimal scontoVD1 { get; set; }
        @AuraEnabled public Decimal scontoVD2 { get; set; }
        @AuraEnabled public Decimal scontoVD3 { get; set; }
        @AuraEnabled public Map<String, String> tipiTrattativaMap { get; set; }
        @AuraEnabled public String tipoTrattativa { get; set; }
        @AuraEnabled public String oldTipoTrattativa { get; set; }//Segnalazione 159B MRicotta
        @AuraEnabled public Map<String, String> modalitaRecuperoMap { get; set; }
        @AuraEnabled public Map<String, String> modalitaRecupero4ProductMap { get; set; } //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
        @AuraEnabled public String modalitaRecupero { get; set; }
        @AuraEnabled public Decimal scontoGG { get; set; }
        @AuraEnabled public Decimal sconto1 { get; set; }
        @AuraEnabled public Decimal sconto2 { get; set; }
        @AuraEnabled public Decimal sconto3 { get; set; }
        @AuraEnabled public Account gg { get; set; }
        @AuraEnabled public Product2 prodotto { get; set; }
        @AuraEnabled public Boolean isNegArt { get; set; }
        @AuraEnabled public Boolean isVd { get; set; }
        @AuraEnabled public Boolean isPN { get; set; }
        @AuraEnabled public Boolean isQMC { get; set; }
        @AuraEnabled public Boolean isValidVd { get; set; }
        @AuraEnabled public Boolean isValidHw { get; set; } //BICSWITCHON aggiungere HW
        @AuraEnabled public Boolean isArticolo { get; set; }
        @AuraEnabled public String idWr { get; set; }
        @AuraEnabled public Decimal fasciaGG { get; set; }
        @AuraEnabled public Decimal fasciaSottogruppoGG { get; set; }
        @AuraEnabled public Decimal listinoGG { get; set; }
        @AuraEnabled public Decimal realUnitPrice { get; set; }
        @AuraEnabled public Decimal realQta { get; set; }
        @AuraEnabled public String optyName { get; set; }

        @AuraEnabled public Decimal scontoFinaleOriginal { get; set; }
        @AuraEnabled public Decimal scontoExtraOriginal { get; set; }

        @AuraEnabled public Boolean clienteFinaleNonFatturabile { get; set; } //BICSWITCHON 16/07/2020
        @AuraEnabled public Decimal recuperoEditable { get; set; } //BICSWITCHON 20/07/2020
        @AuraEnabled public Boolean macrocategoriaAccettata { get; set; } //BICSWITCHON
        @AuraEnabled public Decimal valoreFatturatoMax { get; set; } //BICSWITCHON calcolo Venduto
        @AuraEnabled public String recordTypeName { get; set; } //BICSWITCHON calcolo Venduto
        @AuraEnabled public Decimal qtaKitTemplateTO {get;set;} // //BICSWITCHON POC4 opportunità promo
        @AuraEnabled public Decimal qtaKitTOOriginal  {get;set;} // //BICSWITCHON POC4 opportunità promo
        @AuraEnabled public Boolean creatoDaTO {get;set;} // //BICSWITCHON POC4 opportunità promo
        @AuraEnabled public Boolean promoFissaCampagna {get;set;} // //BICSWITCHON POC4 opportunità promo
        @AuraEnabled public Boolean promoKitTemplateTO {get;set;} // //BICSWITCHON POC4 opportunità promo
        @AuraEnabled public Boolean escludiApprovazione {get;set;} // ///BICSWITCHON POC4 opportunità promo, CR approvazione

        public RigaWrapper() {

        }

        public RigaWrapper(OpportunityLineItem oli, Map<String, String> tipiTrattativa, Map<String, String> modalitaRecupero, Map<String, String> modalitaRecupero4Product) {
            
            String debugPrefix = '### '+className+'.RigaWrapper ';
            
            prodottoId = oli.Product2Id;
            prodottoName = oli.Product2.Name;
            prodottoCodice = oli.Product2.ProductCode;
            prodottoCodiceSottoGruppo = oli.Product2.Z_Sottogruppo__r.ProductCode;
            //prodottoCodice =  oli.Product2.Z_Macrofamiglia__c!=null? oli.Product2.Z_Macrofamiglia__r.ProductCode: oli.Product2.ProductCode; // modificato 20190904
            scontoVD1 = oli.ScontoVD1__c;
            scontoVD2 = oli.ScontoVD2__c;
            scontoVD3 = oli.ScontoVD3__c;
            prodottoRTName = oli.Product2.Recordtype.Name;
            prodottoSquadraId = oli.Product2.Z_Squadra__c;
            prodottoGruppoId = oli.Product2.Z_Gruppo__c;
            prodottoSottoGruppoId = oli.Product2.Z_Sottogruppo__c;
           // System.debug('### BS_GeneraTrattativa:RigaWrapper - oli.Opportunity.QtaKitTemplateTO__c '+ oli.Opportunity.QtaKitTemplateTO__c);

            if(oli.Opportunity.QtaKitTemplateTO__c!=null){
                System.debug('##MIRKO::oli.Opportunity.QtaKitTemplateTO__c::'+oli.Opportunity.QtaKitTemplateTO__c);
                System.debug('##MIRKO::oli.QuantityMDNKitOriginalPromo__c::'+oli.QuantityMDNKitOriginalPromo__c);
                qtaKitTemplateTO = oli.Opportunity.QtaKitTemplateTO__c;
                qtaKitTOOriginal = oli.QuantityMDNKitOriginalPromo__c;
                qta = qtaKitTOOriginal * qtaKitTemplateTO; //BICSWITCHON gestione opportunità promo

               // System.debug('### BS_GeneraTrattativa:RigaWrapper - qtaKitTOOriginal '+qtaKitTOOriginal+' - qtaKitTemplateTO '+qtaKitTemplateTO+' - qta '+qta);
            } else {
                qta = !oli.Opportunity.RecordTypeDevName__c.contains('Promo')? oli.Quantity : oli.QuantityMDNPromo__c; //BICSWITCHON gestione opportunità promo
            }

            unitPrice = oli.UnitPrice;
            nettoIQ = oli.Opportunity.RecordTypeDevName__c.contains('Lavoro')? oli.NettoIQ__c - (oli.ValoreVenduto__c!=null?oli.ValoreVenduto__c:0) : oli.NettoIQ__c;
            scontoBase = oli.ScontoBase__c;
            scontoPromo = oli.ScontoPromo__c;
            scontoFinale = oli.ScontoFinale__c;
            scontoFidelizzazione = oli.ScontoFidelizzazione__c; /*BICSWITCHON POC3 fidelizzazione*/
            scontoExtra = oli.ScontoExtra__c;
            scontoFinaleOriginal = oli.ScontoFinale__c;
            scontoExtraOriginal = oli.ScontoExtra__c;
            margineGG = 0;
            isArticolo = oli.Product2.Recordtype.Name == 'Articolo' ? true : false;
            isPN = oli.PrezzoNetto__c;
            idWr = oli.Id;
            //promozioneId = oli.Promozione__c; BICSWITCHON POC4
            fasciaGG = oli.Product2.Z_Sconto_listino_GG__c;
            fasciaSottogruppoGG = oli.Product2.Z_Sottogruppo__r.Z_Sconto_listino_GG__c!=null ? oli.Product2.Z_Sottogruppo__r.Z_Sconto_listino_GG__c : 0;
            listinoGG = oli.ListinoGG__c;
            isQMC = oli.Product2.Z_QMC__c;
            recupero = 0;
            isValidVd = oli.validVD__c;
            isValidHw = oli.validHW__c; //BICSWITCHON aggiungere HW
            isVd = oli.Canale_di_Vendita__c == 'VD' || oli.Canale_di_Vendita__c == 'HW';// BICSWITCHON aggiungere HW oli.Opportunity.Vendita_Diretta__c
            if (isVd) {
                tipoTrattativa = '12';
                RigaWrapper myRiga = processaRiga(this);
                recupero = myRiga.recupero;
            }
            //isNegArt = (oli.OliType__c=='NegoziazioneArticolo' || oli.Opportunity.Vendita_Diretta__c)?true:false;
            isNegArt = oli.OliType__c == 'NegoziazioneArticolo' ? true : false;
            tipiTrattativaMap = tipiTrattativa;
            modalitaRecuperoMap = modalitaRecupero;
            modalitaRecupero4ProductMap = modalitaRecupero4Product; //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
            realUnitPrice = oli.UnitPriceOLI__c;
            realQta = !oli.Opportunity.RecordTypeDevName__c.contains('Promo')? oli.Quantity : oli.QuantityMDNPromo__c; //BICSWITCHON gestione opportunità promo
            optyName = oli.Opportunity.Codice_Opportunita__c;
            clienteFinaleNonFatturabile = oli.Opportunity.Account.Z_Stato_Fatt__c; //BICSWITCHON 16/07/2020
            recuperoEditable = 0; //BICSWITCHON 20/07/2020
            Utility__c util = Utility__c.getInstance();//BICSWITCHON
            macrocategoriaAccettata=util.Macrocategorie__c.contains(oli.Opportunity.Account.Z_MacroCat__c);//BICSWITCHON
            if(oli.Opportunity.RecordTypeDevName__c == 'Vendita_al_banco' || oli.Opportunity.RecordTypeDevName__c == 'Promo'){//BICSWITCHON POC4 Vendita al banco e Promo
                ggId = oli.Opportunity.Z_GGRiferimento__c;
            }
            accountId = oli.Opportunity.AccountId;
            valoreFatturatoMax = oli.NettoIQ__c - (oli.ValoreVenduto__c != null ? oli.ValoreVenduto__c : 0); //BICSWITCHON POC4 calcolo venduto
            recordTypeName = oli.Opportunity.RecordTypeDevName__c;  //BICSWITCHON POC4 calcolo venduto
            qtaKitTemplateTO = oli.Opportunity.QtaKitTemplateTO__c!=null? oli.Opportunity.QtaKitTemplateTO__c : 1; //BICSWITCHON POC4 opportunità promo
            creatoDaTO = oli.RigaMDNTO__c != null; //BICSWITCHON POC4 opportunità promo
            promoFissaCampagna = oli.Opportunity.PromoFissaCampagna__c; //BICSWITCHON POC4 opportunità promo
            if(oli.Opportunity.RecordTypeDevName__c == 'Promo' && (!oli.Opportunity.PromoFissaCampagna__c || (creatoDaTO && oli.Opportunity.PromoFissaCampagna__c) )){//BICSWITCHON POC4 Promozione
                promozioneId = oli.Opportunity.Campagna_promozionale__c;
            }
            promoKitTemplateTO = oli.Opportunity.PromoKitTemplateTO__c;
            escludiApprovazione = oli.EscludiApprovazione__c; //BICSWITCHON POC4 opportunità promo
            // escludiApprovazione = oli.EscludiApprovazione__c; //BICSWITCHON POC4 opportunità promo
            
            system.debug(debugPrefix+'oli '+oli);
        }
    }

    @AuraEnabled
    public static String calcolaMotivoSpesa(String objectType, String controllerName, String dependentFieldName, String tipoTrattativa) {

        Map<String, List<UtilTrattativa.DisplayWrapper>> getWrapperToDisplay = UtilTrattativa.getWrapperToDisplay(objectType, controllerName, dependentFieldName);
        String dependentItems = JSON.serialize(getWrapperToDisplay);

        //String dependentItems = UtilTrattativa.getWrapperToDisplayJSON(objectType, controllerName, dependentFieldName);




       // System.debug('calcolaMotivoSpesa ' + getWrapperToDisplay);

        return dependentItems;
    }


    @AuraEnabled
    public static List<Decimal> calcolaScontoGG(String ggIdCliente, String productCode, String sourceElement) {


        //RigaWrapper rw =  (RigaWrapper)system.JSON.deserializeStrict(rigaWrapperJS, RigaWrapper.class);


        Boolean success = true;
        String errorMsg = '';


       // System.debug('calcolaScontoGG : ggIdCliente ' + ggIdCliente + ' productCode ' + productCode);
        List<WS_Sconti_New.outputScontiGGBic> wsResponseList = new List<WS_Sconti_New.outputScontiGGBic>();
        WS_Sconti_New.ClientiPort call_WSScontiNew = new WS_Sconti_New.ClientiPort ();

        Integer codiceCliente = 0;
        Integer codiceSede = 0;

        if (String.isNotBlank(ggIdCliente)) {
            String[] arrayClienteSede = ggIdCliente.split('-');
            codiceCliente = Integer.valueOf(arrayClienteSede[0]);
            codiceSede = Integer.valueOf(arrayClienteSede[1]);
        }

        WS_Sconti_New.inputScontiGGBic[] listScontiWS = new WS_Sconti_New.inputScontiGGBic[1];
        WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
        sconto.codiceCliente = codiceCliente;
        sconto.codiceSede = codiceSede;
        sconto.codiceStruttura = productCode;

       // System.debug('calcolaScontoGG codiceCliente=' + sconto.codiceCliente + ' codiceSede=' + sconto.codiceSede + ' codiceStruttura=' + sconto.codiceStruttura);

        //System.debug('calcolaScontoGG sconto ' + sconto);
        listScontiWS.add(sconto);

        wsResponseList = call_WSScontiNew.getScontiGGBic(listScontiWS);
       // System.debug('calcolaScontoGG response ' + wsResponseList);

        List<Decimal> responseDecimal = new List<Decimal>();
        if (wsResponseList != null) {
            for (WS_Sconti_New.outputScontiGGBic scontoFromWS : wsResponseList) {
                Decimal scontoGG = scontoFromWS.sconto != null ? scontoFromWS.sconto : 0;
                Decimal sconto1 = scontoFromWS.sc1 != null ? scontoFromWS.sc1 : 0;
                Decimal sconto2 = scontoFromWS.sc2 != null ? scontoFromWS.sc2 : 0;
                Decimal sconto3 = scontoFromWS.sc3 != null ? scontoFromWS.sc3 : 0;
                responseDecimal.add(scontoGG);
                responseDecimal.add(sconto1);
                responseDecimal.add(sconto2);
                responseDecimal.add(sconto3);
            }
        } else {
            responseDecimal.add(0);
            responseDecimal.add(0);
            responseDecimal.add(0);
            responseDecimal.add(0);
        }

        //String respoString = 'INPUT: ' + ggIdCliente + ', ' + productCode + '.  OUTPUT: ' +JSON.serialize(wsResponseList);
        CustomLog.logDBresult(success, 'BS_GeneraTrattativa.calcolaScontoGG', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList), sourceElement);

        return responseDecimal;
    }


    public class WsWrapper {
        public List<Decimal> responseDecimal { get; set; }
        public Custom_Log__c responseLog { get; set; }

        public WsWrapper(List<Decimal> responseDecimal, Custom_Log__c responseLog) {
            this.responseDecimal = responseDecimal;
            this.responseLog = responseLog;
        }
    }

    /*Vengono mostrati i tipi trattativa disponibili in base alla query fatta nella consolle MDN:
vanno escluse quelle con blocco creazione contenente la data corrente e le sell-in (è possibile vedere sull'oggetto Z_MDN se una trattativa è Sell-in) codice z_mdn
Per la Maschera PN è default la Prezzo Netto (10) Se VD__c = TRUE è default Trattaiva VD (12?)*/
    @AuraEnabled
    public static List<Map<String, String>> picklistTrattativa() {

        List<Map<String, String>> returnMapListPicklist = new List<Map<String, String>>();

        Map<String, String> describeTipoTrattativeMap = new Map<String, String> ();
        List<Schema.PicklistEntry> plett = Trattativa__c.Tipo_Trattativa__c.getDescribe().getPicklistValues();
        for (Schema.PicklistEntry f : plett) {
            describeTipoTrattativeMap.put(f.getValue(), f.getLabel());
        }
       // System.debug('BS_GeneraTrattativa - tipiTrattativa : describeTipoTrattativeMap ' + describeTipoTrattativeMap);

        Map<String, String> describeModalitaRecuperoMap = new Map<String, String> ();
        List<Schema.PicklistEntry> plemr = Trattativa__c.Modalita_Recupero__c.getDescribe().getPicklistValues();
        for (Schema.PicklistEntry f : plemr) {
            describeModalitaRecuperoMap.put(f.getValue(), f.getLabel());
        }
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeModalitaRecuperoMap ' + describeModalitaRecuperoMap);

        Map<String, String> describeMotivoSpesaMap = new Map<String, String> ();
        List<Schema.PicklistEntry> plems = Trattativa__c.Motivo_Spesa__c.getDescribe().getPicklistValues();
        for (Schema.PicklistEntry f : plems) {
            describeMotivoSpesaMap.put(f.getValue(), f.getLabel());
        }
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : describeModalitaRecuperoMap ' + describeMotivoSpesaMap);

        User currentUser = [Select Id,Name,Z_Area__c, Profile.Name from User where Id = :Userinfo.getuserId() LIMIT 1];
        //System.debug('BS_GeneraTrattativa - tipiTrattativa : currentUser ' + currentUser);
        UserPermission__c skipCS = UserPermission__c.getInstance(UserInfo.getProfileId());

        Map<String, String> tipiTrattativeMap = new Map<String, String>();
        Map<String, String> modalitaRecuperoMap = new Map<String, String>();

        if (String.isNotBlank(currentUser.Z_Area__c) || skipCS.GestisciTrattativa__c) {
            List<Z_MDN__c> mdnNoSellinList = [SELECT Id, Z_Codice__c, Z_Canale__c FROM Z_MDN__c WHERE Z_Canale__c != 'Sell in'];
            Set<String> mdnCodeList = new Set<String>();
            for (Z_MDN__c mdn : mdnNoSellinList) {
                mdnCodeList.add(mdn.Z_Codice__c);
            }

            //System.debug('BS_GeneraTrattativa - tipiTrattativa : mdnCodeList ' + mdnCodeList);

            Date todayDate = Date.Today();


            //List<Z_Abilitazioni_MDN__c> abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c, Z_Attiva__c, Name, Id, (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c = :currentUser.Profile.Name AND Z_Operazione__c='Creazione') From Z_Abilitazioni_MDN__c where Z_Region__c=:currentUser.Z_Area__c AND Z_Attiva__c=true order by Z_MDN__c,Z_ModalitaRecupero__c];


            /****/

            //csSkip = false;


            List<Z_Abilitazione_Profili_MDN__c> listaProfili = [
                    SELECT Z_Operazione__c, Z_Nome_profilo__c, Z_MDN__c, Z_Id_profilo__c, Abilitazioni_MDN__r.Z_Attiva__c, Abilitazioni_MDN__r.Z_ModalitaRecupero__c, Abilitazioni_MDN__r.Z_Region__c, Abilitazioni_MDN__r.Z_MDN__c, Abilitazioni_MDN__c
                    FROM Z_Abilitazione_Profili_MDN__c
                    WHERE Z_Nome_profilo__c = :currentUser.Profile.Name
                    AND Z_Operazione__c = 'Creazione'
                    AND Abilitazioni_MDN__r.Z_Region__c = :currentUser.Z_Area__c
                    AND Abilitazioni_MDN__r.Z_Attiva__c = true
            ];

           // System.debug('BS_GeneraTrattativa - tipiTrattativa listaProfili ' + listaProfili);

            List<Z_Abilitazioni_MDN__c> abList = new List<Z_Abilitazioni_MDN__c>();

            if (skipCS.GestisciTrattativa__c) {
                abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c, Z_Attiva__c, Name, Id, (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c = :currentUser.Profile.Name AND Z_Operazione__c = 'Creazione') From Z_Abilitazioni_MDN__c WHERE Z_Attiva__c = true ORDER BY Z_MDN__c, Z_ModalitaRecupero__c];
            } else {
                if (listaProfili.size() > 0) {
                    Set<Id> abIdSet = new Set<Id>();
                    for (Z_Abilitazione_Profili_MDN__c abRofMDN : listaProfili) {
                        abIdSet.add(abRofMDN.Abilitazioni_MDN__c);
                    }


                    abList = [Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c, Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c, Z_Attiva__c, Name, Id, (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r where Z_Nome_profilo__c = :currentUser.Profile.Name AND Z_Operazione__c = 'Creazione') From Z_Abilitazioni_MDN__c where id in :abIdSet];

                   // System.debug('BS_GeneraTrattativa - tipiTrattativa abList ' + abList);

                }
            }


            /****/


            for (Z_Abilitazioni_MDN__c ab : abList) {
                //System.debug('BS_GeneraTrattativa - tipiTrattativa : ab.Z_MDN__c ' + ab.Z_MDN__c + ' ab.Z_BloccoCreazioneA__c ' + ab.Z_BloccoCreazioneA__c + ' todayDate ' + todayDate + ' permetti anno successivo ' + ab.Z_PermettiAnnoSuccessivo__c);
                //BICSWITCHON miglioramento recupero tipo trattativa, recupero quelle presenti nel global value

                if (describeTipoTrattativeMap.get(ab.Z_MDN__c) != null && mdnCodeList.contains(ab.Z_MDN__c) && (ab.Z_PermettiAnnoSuccessivo__c || (!ab.Z_PermettiAnnoSuccessivo__c && !(ab.Z_BloccoCreazioneDa__c <= todayDate && ab.Z_BloccoCreazioneA__c >= todayDate)))) {
                   // System.debug('BS_GeneraTrattativa - tipiTrattativa ' + describeTipoTrattativeMap.get(ab.Z_MDN__c) + ' ' + ab.Z_MDN__c);
                    tipiTrattativeMap.put(describeTipoTrattativeMap.get(ab.Z_MDN__c), ab.Z_MDN__c);
                    modalitaRecuperoMap.put(describeModalitaRecuperoMap.get(ab.Z_ModalitaRecupero__c), ab.Z_ModalitaRecupero__c);
                }
            }
        }

        returnMapListPicklist.add(tipiTrattativeMap);
        returnMapListPicklist.add(modalitaRecuperoMap);
        returnMapListPicklist.add(describeMotivoSpesaMap);

        /*if(giveMeWhat=='tipiTrattativa')
return tipiTrattativeMap;
else if(giveMeWhat=='modalitaRecupero')
return modalitaRecuperoMap;
else if(giveMeWhat=='motivoSpesa')
return describeMotivoSpesaMap;
else
return new Map<String,String>();
*/
        return returnMapListPicklist;
    }

    @AuraEnabled
    public static List<TrattativaMSbyRT__mdt> motiviSpesaByRt() {
        return [SELECT OpportunityRT__c, TipoTrattativa__c, MotiviSpesa__c FROM TrattativaMSbyRT__mdt];
    }



    /*Vengono mostrati i tipi trattativa disponibili in base alla query fatta nella consolle MDN:
vanno escluse quelle con blocco creazione contenente la data corrente e le sell-in (è possibile vedere sull'oggetto Z_MDN se una trattativa è Sell-in) codice z_mdn
Per la Maschera PN è default la Prezzo Netto (10) Se VD__c = TRUE è default Trattaiva VD (12?) - CALCOLO LE DIPENDENZE; LO UTILIZZO SOLO NEL COMPONENTE*/
    @AuraEnabled
    public static Map<Map<String, String>, Map<String, String>> dependentPicklistTrattativa() {
        String isWizard = 'true', isNewOverride = '', isIdTrattativa = '';
        Map<Map<String, String>, Map<String, String>> mappaDependentPicklist = UtilTrattativa.caricaPicklistDipendentiTrattativa(isWizard, isNewOverride, isIdTrattativa);
        return mappaDependentPicklist;
    }

    public class ProductsTable {
        @AuraEnabled public String idProdotto { get; set; }
        @AuraEnabled public String recordtypeName { get; set; }
        @AuraEnabled public String idSquadra { get; set; }
        @AuraEnabled public String idGruppo { get; set; }
        public ProductsTable(Product2 prod) {
            this.idProdotto = prod.Id;
            this.recordtypeName = prod.Recordtype.Name;
            this.idSquadra = prod.Z_Squadra__c;
            this.idGruppo = prod.Z_Gruppo__c;
        }
    }

    /*
    // BICSWITCHON ottimizzazione, passata unica mappa per Account
    public static Trattativa__c generaTrattativaCustom(Opportunity opty, RigaWrapper rigaWr, Map<String, Boolean> accountIdScontoMerceMap, Map<String, String> accountIdNameMap, String ExtId4GeneraTrattative, String articoloFamiglia, Boolean isTTGruppo) {
    */
    // BICSWITCHON ottimizzazione, passata unica mappa per prodotto
    //public static Z_Righe_MDN__c generaRigaCustom(RigaWrapper rigaWr, Map<String, Decimal> idQtaMinProduct, Map<String, Decimal> idQtaProduct, Map<String, String> idNomeProduct, String type) {
    public static Z_Righe_MDN__c generaRigaCustom(RigaWrapper rigaWr, Map<Id, Product2> productsMap, String type) {

        String debugPrefix = '### '+className+'.generaRigaCustom ';
        
       // System.debug('generaRigaCustom type ' + type);
        Z_Righe_MDN__c rigaTT = new Z_Righe_MDN__c();
        rigaTT.Z_Prodotto__c = rigaWr.prodottoId;
       // System.debug('generaRigaCustom rigaWr.qta ' + rigaWr.qta + ' rigaWr.qtaKitTemplateTO ' + rigaWr.qtaKitTemplateTO);
        //05/07/2021:ABorsani:replaced for BICSWT-1194 Nel genera trattativa da opportunità Promo kit, moltiplica due volte per il numero di kit.
        //rigaTT.Z_Quantit_Target__c = rigaWr.qta*rigaWr.qtaKitTemplateTO; // BICSWITCHON POC 4 integrazione per opportunità promo
        rigaTT.Z_Quantit_Target__c = rigaWr.qta; // BICSWITCHON POC 4 integrazione per opportunità promo
        //

        // BICSWITCHON ottimizzazione
        //rigaTT.Z_QtaMinAcq__c = idQtaMinProduct.get(rigaWr.prodottoId);
        rigaTT.Z_QtaMinAcq__c = productsMap.get(rigaWr.prodottoId).Z_QtaMinAcq__c;
        // BICSWITCHON ottimizzazione
        //rigaTT.Z_Qconfezione__c = idQtaProduct.get(rigaWr.prodottoId);
        rigaTT.Z_Qconfezione__c = productsMap.get(rigaWr.prodottoId).Z_Quantit_confezione__c;
       // System.debug('rigaWr.recuperoEditable ' + rigaWr.recuperoEditable);
        if (rigaWr.tipoTrattativa == '01') {
            rigaTT.Z_Contributo__c = rigaWr.recuperoEditable;
            rigaTT.Recupero_Stimato__c = rigaWr.recuperoEditable;
        }
        
        if(checkRigaQMC(rigaWr)){
            rigaTT.Recupero_Stimato__c  = rigaWr.recGGCom;
            rigaTT.Z_Contributo__c      = rigaWr.recGGCom;
        }
        
       // System.debug('debug generaRigaCustom ' + rigaWr.unitPrice + ' ' + rigaWr.realQta);
        rigaTT.Z_Prezzo_RR__c = (rigaWr.unitPrice / (rigaWr.realQta != null ? rigaWr.realQta : 1)).setScale(4);
        //rigaTT.Z_Prezzo_RR__c = rigaWr.realUnitPrice.setScale(4);
        if (type == 'NPNG' || type == 'NPN') {
            //if(type=='NPNG'){
            rigaTT.Z_Fatt_Target_Famiglia__c = rigaWr.nettoIQ;
            // }

            //rigaTT.Z_NettospecMF__c = rigaWr.nettoIQ;
            rigaTT.Z_NettospecMF__c = rigaWr.realUnitPrice.setScale(4);
        } else {
            rigaTT.Z_NettospecMF__c = (rigaWr.nettoIQ / (rigaWr.qta != null ? rigaWr.qta : 1)).setScale(4);
        }
        //BICSWITCHON

        
        rigaTT.Z_Sconto_Base__c = rigaWr.scontoBase;
        rigaTT.ScontoPromo__c = rigaWr.scontoPromo;
        rigaTT.Z_Sconto__c = rigaWr.scontoFinale;
        rigaTT.Z_Articolo__c = rigaWr.isArticolo;
        rigaTT.Z_Codice_prodotto__c = rigaWr.prodottoCodice;
        rigaTT.Z_Sconto_GG__c = rigaWr.scontoGG;
        rigaTT.Z_Margine_GG__c = rigaWr.margineGG;
        rigaTT.Promozione__c = rigaWr.promozioneId;
        rigaTT.GenerataDaTO__c = rigaWr.creatoDaTO;
        rigaTT.EscludiApprovazione__c = rigaWr.escludiApprovazione;


        if (type == 'NegArt' || type == 'PN') {
            rigaTT.Z_Scost_Listini__c = rigaWr.fasciaSottogruppoGG;
        } else {
            rigaTT.Z_Scost_Listini__c = rigaWr.fasciaGG;
        }

       // System.debug('debug generaRigaCustom ' + rigaWr.listinoGG + ' ' + rigaWr.realQta);
        if (type == 'NPNG' || type == 'NPN') {
            rigaTT.Z_Prezzo_GG_st__c = ((rigaWr.listinoGG != null ? (rigaWr.listinoGG).setScale(4) : 0) / (rigaWr.qta != null ? rigaWr.qta : 1));
        } else {
            rigaTT.Z_Prezzo_GG_st__c = ((rigaWr.listinoGG != null ? (rigaWr.listinoGG).setScale(4) : 0) / (rigaWr.realQta != null ? rigaWr.realQta : 1));
        }

        rigaTT.Z_Sconto1__c = rigaWr.ScontoVD1;
        rigaTT.Z_Sconto2__c = rigaWr.ScontoVD2;
        rigaTT.Z_Sconto3__c = rigaWr.ScontoVD3;

        // BICSWITCHON ottimizzazione
        // rigaTT.Name = idNomeProduct.get(rigaWr.prodottoId);
        rigaTT.Name = productsMap.get(rigaWr.prodottoId).Name;
        
        system.debug(debugPrefix+'rigaWr '+rigaWr+' rigaTT '+rigaTT);

        return rigaTT;
    }
    
    /**
     * @param rigaWr: wrapper proveniente dal componente Lightning BS_GeneraTrattativa
     *
     * @return: true se la riga MDN è associata ad un QMC per determinate trattative e recuperi
     */
    @TestVisible
    static Boolean checkRigaQMC(RigaWrapper rigaWr) {
    
        //21/02/2022:ABorsani:replaced for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
        //return rigaWr.prodottoName == 'QMC SU COMMESSA' && ((rigaWr.tipoTrattativa == '06' && rigaWr.modalitaRecupero == 'MR02') ||
        //        (rigaWr.tipoTrattativa == '11' && rigaWr.modalitaRecupero == 'MR00'));
        return checkValidQMCSettings(rigaWr.prodottoName, rigaWr.tipoTrattativa, rigaWr.modalitaRecupero);
        //
    }
    
    //21/02/2022:ABorsani:added for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
    /**
     * @param prodName:     nome del prodotto
     * @param tipoTratt:    codice tipo trattativa
     * @param modRec:       codice modalità di recupero
     *
     * @return: true se la combinazione ammessa sia applicarsi per i QMC
     */
    public static boolean checkValidQMCSettings(String prodName, String tipoTratt, String modRec){
    
        system.debug(   '### '+className +'.checkValidQMCSettings prodName ['+ prodName+'] - '+
                        '['+tipoTratt+'] - ['+ modRec +']');
    
        return prodName == 'QMC SU COMMESSA' && ((tipoTratt == '06' && modRec == 'MR02') ||
                                                (tipoTratt== '11' && modRec == 'MR00'));
    }
    //
    
    /*
    Deve essere generata una trattativa per ogni gg+tipo tratt+mod recupero+sconto finale uguale se abbiamo più righe della stessa squadra con sconti diversi.
    Se squadra = ma un gruppo e un sottogruppo guardo lo sconto finale, se è uguale accorpo tutto a livello di squadra e creo una trattativa unica. Se invece gli sconti sono diversi creo due trattative distinte.
    */
    //BICSWITCHON POC2-96 aggiunto metodo
    public static Boolean qualifiedFatturCentr(String modRecupero){
        Boolean returnVal = false;
        Utility__c utility = Utility__c.getInstance();
        if(String.isNotBlank(utility.MRFatturazioneCentralizzata__c) && utility.MRFatturazioneCentralizzata__c.contains(modRecupero)){
            returnVal=true;
        }
        return returnVal;
    }

    public static Boolean retrieveFattCentrString(Map<Id,Account> accountsMap, Map<Id,Product2> productsMap, RigaWrapper rw){
        //BICSWITCHON POC2-96 aggiunto qualifiedFatturCentr(rw.modalitaRecupero)
        String macroListString = accountsMap.get(rw.ggId)!=null && qualifiedFatturCentr(rw.modalitaRecupero) && accountsMap.get(rw.ggId).FamiglieFattCentralizzata__c!=null?accountsMap.get(rw.ggId).FamiglieFattCentralizzata__c:'';
        Boolean returnValue = String.isNotBlank(macroListString) &&
                (macroListString.contains(productsMap.get(rw.prodottoId).ProductCode) ||
                        (productsMap.get(rw.prodottoId).Z_Macrofamiglia__c != null && macroListString.contains(productsMap.get(rw.prodottoId).Z_Macrofamiglia__r.ProductCode)))?
                true:false;
        return returnValue;
    }

    public static String retreiveCompSquadre(Map<Id,Product2> productsMap, RigaWrapper rw, Boolean isArticolo) {
        return isArticolo ? productsMap.get(rw.prodottoId).Z_Sottogruppo__r.CompatibilitaSquadre__c : productsMap.get(rw.prodottoId).CompatibilitaSquadre__c;
    }


    @AuraEnabled
    public static Map<Trattativa__c, List<Z_Righe_MDN__c>> generaTrattative(String totalRigheList, Opportunity opty) {

       // System.debug('BS_GeneraTrattativa - generaTrattative: before DESERIALIZE totalRigheList ' + totalRigheList + ' opty ' + opty);
        List<RigaWrapper> righePNList = new List<RigaWrapper> ();
        List<RigaWrapper> righeNegArtList = new List<RigaWrapper> ();
        List<RigaWrapper> righeNPNList = new List<RigaWrapper> ();
        List<RigaWrapper> righetotalList = new List<RigaWrapper> ();
        Map<String,String> mapTratPromozione = new Map<String, String>();//BICSWITCHON POC4 Promozione
        if (String.isNotBlank(totalRigheList) && totalRigheList != '[]') {
            righetotalList = (List<RigaWrapper>) JSON.deserialize(totalRigheList, List<RigaWrapper>.Class);
        }

       // System.debug('BS_GeneraTrattativa - generaTrattative: after DESERIALIZE righetotalList ' + righetotalList);
        //system.debug('BS_GeneraTrattativa - generaTrattative: righetotalList ' + righetotalList);
        Set<Id> uniqueListGG = new Set<Id>();
        Set<String> idProductsList = new Set<String>();


        for (RigaWrapper rigaWr : righetotalList) {

            if (rigaWr.isPN) {
                righePNList.add(rigaWr);
            } else if (rigaWr.isNegArt) {
                righeNegArtList.add(rigaWr);
            } else {
                righeNPNList.add(rigaWr);
            }

            // BICSWITCHON ottimizzazione 
            uniqueListGG.add(rigaWr.ggId);
            idProductsList.add(rigaWr.prodottoId);
        }

        Map<RigaWrapper,String> rowcompSquadreMap = new Map<RigaWrapper,String>();

        // BICSWITCHON ottimizzazione popolate mappe
        Map<Id,Product2> productsMap = new Map<Id, Product2>([SELECT Id, ProductCode, Z_Quantit_confezione__c, Z_QtaMinAcq__c, Name, Z_Macrofamiglia__c, Z_Macrofamiglia__r.ProductCode, CompatibilitaSquadre__c, Z_Sottogruppo__r.CompatibilitaSquadre__c FROM Product2 WHERE Id in :idProductsList]);
        Map<Id,Account> accountsMap = new Map<Id, Account>([SELECT Id, Name, Z_Sconto_Merce__c, FamiglieFattCentralizzata__c FROM Account WHERE Id in:uniqueListGG]);

        List<String> uKTrattativaPNList = new List<String>();
        for (RigaWrapper rigaWr : righePNList) {

            // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro
            Boolean fattCentr = retrieveFattCentrString(accountsMap, productsMap, rigaWr);
           // System.debug('fattCentr 0 ' + fattCentr);
            String compSquadre = retreiveCompSquadre(productsMap, rigaWr, true);


            String uKTrattativaPN = compSquadre+'_'+fattCentr+'_'+rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.isPN + '_' + rigaWr.isNegArt + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
            if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e Promo
                uKTrattativaPN = rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione;
            }
            if (!uKTrattativaPNList.contains(uKTrattativaPN))
                uKTrattativaPNList.add(uKTrattativaPN);

            mapTratPromozione.put(uKTrattativaPN,rigaWr.promozioneId);//BICSWITCHON POC 4 aggiunta promozione

            if(productsMap.get(rigaWr.prodottoId).Z_Sottogruppo__r.CompatibilitaSquadre__c!=null){
                rowcompSquadreMap.put(rigaWr,productsMap.get(rigaWr.prodottoId).Z_Sottogruppo__r.CompatibilitaSquadre__c);
            }
        }

        List<String> uKTrattativaNegArtList = new List<String>();
        for (RigaWrapper rigaWr : righeNegArtList) {
            // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro

            Boolean fattCentr = retrieveFattCentrString(accountsMap, productsMap, rigaWr);
           // System.debug('fattCentr 1 ' + fattCentr);
            String compSquadre = retreiveCompSquadre(productsMap, rigaWr, true);
            String uKTrattativaNegArt = compSquadre+'_'+fattCentr+'_'+rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.isPN + '_' + rigaWr.isNegArt + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione;
            if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e Promo
                uKTrattativaNegArt = rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione;
            }
            if (!uKTrattativaNegArtList.contains(uKTrattativaNegArt))
                uKTrattativaNegArtList.add(uKTrattativaNegArt);

            mapTratPromozione.put(uKTrattativaNegArt,rigaWr.promozioneId);//BICSWITCHON POC 4 aggiunta promozione

            if(productsMap.get(rigaWr.prodottoId).Z_Sottogruppo__r.CompatibilitaSquadre__c!=null){
                rowcompSquadreMap.put(rigaWr,productsMap.get(rigaWr.prodottoId).Z_Sottogruppo__r.CompatibilitaSquadre__c);
            }
        }

        List<String> uKTrattativaNPNList = new List<String>();
        for (RigaWrapper rigaNPN : righeNPNList) {
            // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro

            Boolean fattCentr = retrieveFattCentrString(accountsMap, productsMap, rigaNPN);
           // System.debug('fattCentr 2 ' + fattCentr);
            String compSquadre = retreiveCompSquadre(productsMap, rigaNPN, false);
            String uKTrattativaNPN =  compSquadre+'_'+fattCentr+'_'+rigaNPN.ggId + '_' + rigaNPN.tipoTrattativa + '_' + rigaNPN.modalitaRecupero + '_' + rigaNPN.isPN + '_' + rigaNPN.isNegArt + '_' + rigaNPN.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
            if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e Promo
                uKTrattativaNPN =  rigaNPN.ggId + '_' + rigaNPN.tipoTrattativa + '_' + rigaNPN.modalitaRecupero + '_' + rigaNPN.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
            }
           // System.debug('uKTrattativaNPN ' + uKTrattativaNPN);
            if (!uKTrattativaNPNList.contains(uKTrattativaNPN))
                uKTrattativaNPNList.add(uKTrattativaNPN);

            mapTratPromozione.put(uKTrattativaNPN,rigaNPN.promozioneId);//BICSWITCHON POC 4 aggiunta promozione

            if(productsMap.get(rigaNPN.prodottoId).CompatibilitaSquadre__c!=null){
                rowcompSquadreMap.put(rigaNPN,productsMap.get(rigaNPN.prodottoId).CompatibilitaSquadre__c);
            }
        }



        /* // BICSWITCHON ottimizzazione popolate mappe
       Map<String, String> idNomeProduct = new Map<String, String>();
       Map<String, Decimal> idQtaProduct = new Map<String, Decimal>();
       Map<String, Decimal> idQtaMinProduct = new Map<String, Decimal>();
       //List<Product2> prodottiList = [SELECT Id, Z_Quantit_confezione__c, Z_QtaMinAcq__c, Name FROM Product2 WHERE Id in :idProductsStringList];

       for (Product2 prod : prodottiList) {
           idNomeProduct.put(prod.Id, prod.Name);
           idQtaProduct.put(prod.Id, prod.Z_Quantit_confezione__c);
           idQtaMinProduct.put(prod.Id, prod.Z_QtaMinAcq__c);
       }

        Map<String, String> accountIdNameMap = new Map<String, String>();
        Map<String, Boolean> accountIdScontoMerceMap = new Map<String, Boolean>();

        List<Account> ggAccountList = [SELECT Id, Name, Z_Sconto_Merce__c FROM Account WHERE Id in:uniqueListGG];
        for (Account acc : ggAccountList) {
            accountIdNameMap.put(acc.Id, acc.Name);
            accountIdScontoMerceMap.put(acc.Id, acc.Z_Sconto_Merce__c);
        }
        */



       // System.debug('BS_GeneraTrattativa - generaTrattative: uKTrattativaPNList ' + uKTrattativaPNList);

        Map<Trattativa__c, List<Z_Righe_MDN__c>> mappaTTrigheTT = new Map<Trattativa__c, List<Z_Righe_MDN__c>>();

        if (uKTrattativaPNList.size() > 0) {
            for (String uk : uKTrattativaPNList) {
                Trattativa__c ttPN = new Trattativa__c();
                List<Z_Righe_MDN__c> righeTTList = new List<Z_Righe_MDN__c>();
                Integer countRows = 0;

                for (RigaWrapper rigaWr : righePNList) {
                    Map<Id,Decimal> idOliFattTargetMap = new Map<Id,Decimal>(); //BICSWITCHON POC4 Calcolo Venduto
                    // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro

                    Boolean fattCentr = retrieveFattCentrString(accountsMap, productsMap, rigaWr);
                   // System.debug('fattCentr 3 ' + fattCentr);
                    String compSquadre = retreiveCompSquadre(productsMap, rigaWr, true);
                    String uKTrattativaPN = compSquadre+'_'+fattCentr + '_' + rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.isPN + '_' + rigaWr.isNegArt + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                    if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e Promo
                        uKTrattativaPN = rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_'+ rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                    }
                    if (uk == uKTrattativaPN) {
                        countRows += 1;
                        if (countRows == 1) {

                            ttPN = generaTrattativaCustom(opty, rigaWr, accountsMap, uKTrattativaPN, 'Articolo', false, mapTratPromozione.get(uKTrattativaPN));
                        }
                       // System.debug('BS_GeneraTrattativa - generaTrattative: PN rigaWr ' + rigaWr);
                        //Z_Righe_MDN__c rigaTT = generaRigaCustom(rigaWr, idQtaMinProduct, idQtaProduct, idNomeProduct, 'PN');
                        Z_Righe_MDN__c rigaTT = generaRigaCustom(rigaWr, productsMap, 'PN');

                        //BICSWITCHON POC4 calcolo venduto
                       // System.debug('idOliFattTargetMap insert 1 ' + rigaWr.idWr);
                        /*
                        idOliFattTargetMap.put(rigaWr.idWr,rigaWr.nettoIQ); //BICSWITCHON POC4 calcolo venduto
                        if(idOliFattTargetMap.size()>0){
                            String pesoFatturatoTarget = '';
                            for(Id oliId : idOliFattTargetMap.keySet()){
                                Decimal pesoRiga = (idOliFattTargetMap.get(oliId)/rigaTT.Z_Fatt_Target_Famiglia__c).setScale(2);
                                pesoFatturatoTarget += ''+oliId+'|'+pesoRiga+';';
                            }
                            rigaTT.PesoFatturatoTarget__c = pesoFatturatoTarget; //BICSWITCHON POC4 calcolo venduto
                        }
                        */
                        Decimal pesoRiga = (rigaWr.nettoIQ/(rigaTT.Z_Quantit_Target__c*rigaTT.Z_Prezzo_RR__c)).setScale(2);
                        //Decimal pesoRiga = 1;
                        String pesoFatturatoTarget = ''+rigaWr.idWr+'|'+pesoRiga+';';
                        rigaTT.PesoFatturatoTarget__c = pesoFatturatoTarget; //BICSWITCHON POC4 calcolo venduto

                        righeTTList.add(rigaTT);
                    }
                }
                if (String.isNotBlank(ttPN.Descrizione__c) && righeTTList.size()>0)
                    mappaTTrigheTT.put(ttPN, righeTTList);
            }
        }
       // System.debug('BS_GeneraTrattativa - generaTrattative: PN mappaTTrigheTT ' + mappaTTrigheTT);

       // System.debug('BS_GeneraTrattativa - generaTrattative: uKTrattativaNegArtList ' + uKTrattativaNegArtList);

        if (uKTrattativaNegArtList.size() > 0) {
            for (String uk : uKTrattativaNegArtList) {
                Trattativa__c ttNegArt = new Trattativa__c();
                List<Z_Righe_MDN__c> righeTTList = new List<Z_Righe_MDN__c>();
                Integer countRows = 0;

                for (RigaWrapper rigaWr : righeNegArtList) {
                    Map<Id,Decimal> idOliFattTargetMap = new Map<Id,Decimal>(); //BICSWITCHON POC4 Calcolo Venduto
                    // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro

                    Boolean fattCentr = retrieveFattCentrString(accountsMap, productsMap, rigaWr);
                   // System.debug('fattCentr 4 ' + fattCentr);
                    String compSquadre = retreiveCompSquadre(productsMap, rigaWr, true);
                    String uKTrattativaNegArt = compSquadre+'_'+fattCentr+'_'+rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.isPN + '_' + rigaWr.isNegArt + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                    if(opty.RecordTypeDevName__c == 'Vendita_al_banco'  || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e Promo
                        uKTrattativaNegArt = rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_'+ rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                    }
                    if (uk == uKTrattativaNegArt) {
                        countRows += 1;
                        if (countRows == 1) {
                            ttNegArt = generaTrattativaCustom(opty, rigaWr, accountsMap, uKTrattativaNegArt, 'Articolo', false,mapTratPromozione.get(uKTrattativaNegArt));
                        }
                       // System.debug('BS_GeneraTrattativa - generaTrattative: NegArt rigaWr ' + rigaWr);
                        //Z_Righe_MDN__c rigaTT = generaRigaCustom(rigaWr, idQtaMinProduct, idQtaProduct, idNomeProduct, 'NegArt');
                        Z_Righe_MDN__c rigaTT = generaRigaCustom(rigaWr, productsMap, 'NegArt');
                        //BICSWITCHON POC4 calcolo venduto
                       // System.debug('idOliFattTargetMap insert 2 ' + rigaWr.idWr);
                        /*
                        idOliFattTargetMap.put(rigaWr.idWr,rigaWr.nettoIQ); //BICSWITCHON POC4 calcolo venduto
                        if(idOliFattTargetMap.size()>0){
                            String pesoFatturatoTarget = '';
                            for(Id oliId : idOliFattTargetMap.keySet()){
                                Decimal pesoRiga = (idOliFattTargetMap.get(oliId)/rigaTT.Z_Fatt_Target_Famiglia__c).setScale(2);
                                pesoFatturatoTarget += ''+oliId+'|'+pesoRiga+';';
                            }
                           // System.debug('idOliFattTargetMap peso ' + pesoFatturatoTarget);
                            rigaTT.PesoFatturatoTarget__c = pesoFatturatoTarget; //BICSWITCHON POC4 calcolo venduto
                        }
                        */
                        //Decimal pesoRiga = 1.00;
                        Decimal pesoRiga = (rigaWr.nettoIQ/(rigaTT.Z_Quantit_Target__c*rigaTT.Z_Prezzo_RR__c)).setScale(2);
                        String pesoFatturatoTarget = ''+rigaWr.idWr+'|'+pesoRiga+';';
                        rigaTT.PesoFatturatoTarget__c = pesoFatturatoTarget; //BICSWITCHON POC4 calcolo venduto
                        righeTTList.add(rigaTT);
                    }
                }
                if (String.isNotBlank(ttNegArt.Descrizione__c) && righeTTList.size()>0)
                    mappaTTrigheTT.put(ttNegArt, righeTTList);
            }
        }
       // System.debug('BS_GeneraTrattativa - generaTrattative: NegArt mappaTTrigheTT ' + mappaTTrigheTT);

        List<ProductsTable> productTable = new List<ProductsTable>();

        Map<String, String> squadraGruppoMap = new Map<String, String>();
        Map<String, String> gruppoSottogruppoMap = new Map<String, String>();
        List<Product2> productList = [SELECT Id, Recordtype.Name, Z_Gruppo__c,Z_Sottogruppo__c, Z_Squadra__c FROM Product2 WHERE Id in :idProductsList];


        List<String> squadreIdList = new List<String>();
        List<String> gruppiIdList = new List<String>();

        for (Product2 prod : productList) {
            ProductsTable rigaPT = new ProductsTable(prod);
            productTable.add(rigaPT);

            if (prod.Recordtype.Name.equalsIgnoreCase('Gruppo')) {

                squadraGruppoMap.put(prod.Id, prod.Z_Squadra__c);
                squadreIdList.add(prod.Z_Squadra__c);
            } else if (prod.Recordtype.Name.equalsIgnoreCase('Sottogruppo')) {
                //squadraGruppoMap.put(prod.Id,prod.Z_Squadra__c);
                gruppoSottogruppoMap.put(prod.Z_Squadra__c, prod.Z_Gruppo__c);
                gruppiIdList.add(prod.Z_Gruppo__c);

            }
        }

        Map<String, List<String>> mappaSquadraGruppi = new Map<String, List<String>>();
        Map<String, List<String>> mappaGruppiSottogruppi = new Map<String, List<String>>();
        for (RigaWrapper rigaWr : righeNPNList) {
            List<String> emptyString = new List<String>();
            if (rigaWr.prodottoRTName == 'Squadra') {
                mappaSquadraGruppi.put(rigaWr.prodottoId, emptyString);
            }
            if (rigaWr.prodottoRTName == 'Gruppo') {
                mappaGruppiSottogruppi.put(rigaWr.prodottoId, emptyString);
            }
        }

        for (RigaWrapper rigaWr : righeNPNList) {
            if (rigaWr.prodottoRTName == 'Gruppo') {
                List<String> tempList = mappaSquadraGruppi.get(rigaWr.prodottoSquadraId);
                if (tempList != null) {
                    tempList.add(rigaWR.prodottoId);
                    mappaSquadraGruppi.put(rigaWr.prodottoSquadraId, tempList);
                }
            }

            if (rigaWr.prodottoRTName == 'Sottogruppo') {
                List<String> tempList = mappaGruppiSottogruppi.get(rigaWr.prodottoGruppoId);
                if (tempList != null) {
                    tempList.add(rigaWR.prodottoId);
                    mappaGruppiSottogruppi.put(rigaWr.prodottoGruppoId, tempList);
                }
            }
        }


        for (RigaWrapper rigaWr : righeNPNList) {
            if (rigaWr.prodottoRTName == 'Gruppo') {
                List<String> tempList = mappaSquadraGruppi.get(rigaWr.prodottoSquadraId);
                if (tempList == null) {
                    List<String> myList = new List<String>();
                    myList.add(rigaWR.prodottoId);
                    mappaSquadraGruppi.put(rigaWr.prodottoSquadraId, myList);
                }
            }
            if (rigaWr.prodottoRTName == 'Sottogruppo') {
                List<String> tempList = mappaGruppiSottogruppi.get(rigaWr.prodottoGruppoId);
                if (tempList == null) {
                    List<String> myList = new List<String>();
                    myList.add(rigaWR.prodottoId);
                    mappaGruppiSottogruppi.put(rigaWr.prodottoGruppoId, myList);
                }
            }
        }


       // System.debug('BS_GeneraTrattativa - generaTrattative: mappaSquadraGruppi ' + mappaSquadraGruppi);
       // System.debug('BS_GeneraTrattativa - generaTrattative: mappaGruppiSottogruppi ' + mappaGruppiSottogruppi);


       // System.debug('BS_GeneraTrattativa - generaTrattative: uKTrattativaNPNList ' + uKTrattativaNPNList);
        //List<>
        if (uKTrattativaNPNList.size() > 0) {
            List<String> processedRows = new List<String>();
            List<RigaWrapper> finalRigheNPNList = new List<RigaWrapper>();
            for (RigaWrapper rigaWr : righeNPNList) {
                if (rigaWr.prodottoRTName == 'Squadra') {
                    finalRigheNPNList.add(rigaWr);
                }
            }
            for (RigaWrapper rigaWr : righeNPNList) {
                if (rigaWr.prodottoRTName != 'Squadra') {
                    finalRigheNPNList.add(rigaWr);
                }
            }


            for (String uk : uKTrattativaNPNList) {
                Trattativa__c ttNPN = new Trattativa__c();

                List<Z_Righe_MDN__c> righeTTList = new List<Z_Righe_MDN__c>();
                Integer countRows = 1;

                List<String> processedRowsMaster = new List<String>();

                for (RigaWrapper rigaWr : finalRigheNPNList) {
                    Map<Id,Decimal> idOliFattTargetMap = new Map<Id,Decimal>(); //BICSWITCHON POC4 Calcolo Venduto
                    // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro

                    Boolean fattCentr = retrieveFattCentrString(accountsMap, productsMap, rigaWr);
                   // System.debug('fattCentr 5 ' + fattCentr);
                    String compSquadre = retreiveCompSquadre(productsMap, rigaWr, false);
                    String uKTrattativaNPN = compSquadre+'_'+fattCentr+'_'+rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.isPN + '_' + rigaWr.isNegArt + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                    if(opty.RecordTypeDevName__c == 'Vendita_al_banco'  || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e promo
                        uKTrattativaNPN = rigaWr.ggId + '_' + rigaWr.tipoTrattativa + '_' + rigaWr.modalitaRecupero + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                    }
                   // System.debug('rigawrapper processedRows ' + processedRows + '  uk ' + uk + ' uKTrattativaNPN ' + uKTrattativaNPN + ' rigaWr.prodottoId ' + rigaWr.prodottoId);
                    if (uk == uKTrattativaNPN && !processedRows.contains(rigaWr.prodottoId + '' + rigaWr.ggId) ) {
                       // System.debug('crea ' + rigaWr.prodottoId);
                        if (countRows == 1) {
                           // System.debug('BS_GeneraTrattativa - generaTrattative: NPN UK ' + uKTrattativaNPN);
                            ttNPN = generaTrattativaCustom(opty, rigaWr, accountsMap, uKTrattativaNPN, 'Famiglia', false,mapTratPromozione.get(uKTrattativaNPN));
                        }


                        //Z_Righe_MDN__c rigaTT = generaRigaCustom(rigaWr, idQtaMinProduct, idQtaProduct, idNomeProduct, 'NPN');
                        Z_Righe_MDN__c rigaTT = generaRigaCustom(rigaWr, productsMap, 'NPN');
                       // System.debug('idOliFattTargetMap insert 3 ' + rigaWr.idWr);
                        idOliFattTargetMap.put(rigaWr.idWr,rigaWr.nettoIQ); //BICSWITCHON POC4 calcolo venduto
                        processedRowsMaster.add(rigaWr.idWr);

                       // System.debug('creazione riga mdn 1 ' + rigaTT.Name + ' ' + rigaWr.prodottoRTName);


                        if (rigaWr.prodottoRTName == 'Squadra') {
                            List<String> idGruppiList = mappaSquadraGruppi.get(rigaWr.prodottoId);
                           // System.debug('latrapidGruppiList ' + idGruppiList);
                            if (idGruppiList != null) {

                                for (RigaWrapper rigaWrGroups : finalRigheNPNList) {
                                    // BICSWITCHON - aggiunte famiglie centralizzazione GG nel filtro

                                    Boolean fattCentrG = retrieveFattCentrString(accountsMap, productsMap, rigaWrGroups);
                                   // System.debug('fattCentr 6 ' + fattCentrG);
                                    String compSquadreG = retreiveCompSquadre(productsMap, rigaWr, false);
                                    //String uKTrattativaNPN = rigaWr.ggId+'_'+rigaWr.tipoTrattativa+'_'+rigaWr.modalitaRecupero+'_'+rigaWr.isPN+'_'+rigaWr.isNegArt;
                                    String uKTrattativaNPNInside = compSquadreG+'_'+fattCentrG+'_'+rigaWrGroups.ggId + '_' + rigaWrGroups.tipoTrattativa + '_' + rigaWrGroups.modalitaRecupero + '_' + rigaWrGroups.isPN + '_' + rigaWrGroups.isNegArt + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                                    if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo'){//BICSWICHON POC4 Vendita al banco e Promo
                                        uKTrattativaNPNInside = rigaWrGroups.ggId + '_' + rigaWrGroups.tipoTrattativa + '_' + rigaWrGroups.modalitaRecupero + '_' + rigaWr.promozioneId; //BICSWITCHON POC 4 aggiunta promozione
                                    }

                                    //system.debug('isSquadra processedRows ' + processedRows + ' rigaWrGroups.prodottoId ' + rigaWrGroups.prodottoId + ' rigaWr.prodottoId ' + rigaWr.prodottoId );
                                   // System.debug('###debug for myhome rigaWr ' + rigaWr);
                                   // System.debug('###debug for myhome rigaWr.prodottoId ' + rigaWr.prodottoId);
                                   // System.debug('###debug for myhome rigaWrGroups.prodottoId ' + rigaWrGroups.prodottoId);
                                   // System.debug('###debug for myhome uKTrattativaNPNInside' + uKTrattativaNPNInside);
                                   // System.debug('###debug for myhome uKTrattativaNPN ' + uKTrattativaNPN);
                                   // System.debug('###debug for myhome idGruppiList ' + idGruppiList);

                                    /* 0012000000OFdP1AAL_06_MR01_false_false
                                     0012000000OFdP1AAL_06_MR01_false_false
                                     0012000000OFdP1AAL_06_MR01_false_false
                                     0012000000OFdP1AAL_06_MR01_false_false*/


                                    if (
                                            (uKTrattativaNPNInside == uKTrattativaNPN && rigaWrGroups.prodottoRTName == 'Squadra' && rigaWrGroups.prodottoId == rigaWr.prodottoId && !processedRowsMaster.contains(rigaWrGroups.idWr)) //condizioni che verificano se è un'altra squadra su quel prodotto
                                                    || (uKTrattativaNPNInside == uKTrattativaNPN && idGruppiList.contains(rigaWrGroups.prodottoId) && !processedRows.contains(rigaWr.prodottoId + '' + rigaWr.ggId) && !processedRows.contains(rigaWrGroups.prodottoId + '' + rigaWrGroups.ggId) && rigaWrGroups.prodottoId != rigaWr.prodottoId)
                                            ) {
                                       // System.debug('aggiungo 2');
                                        processedRows.add(rigaWrGroups.prodottoId + '' + rigaWrGroups.ggId);
                                        processedRowsMaster.add(rigaWrGroups.idWr);
                                        if (rigaWr.scontoFinale == rigaWrGroups.scontoFinale) {
                                           // System.debug('adddddebug totale ' + rigaTT.Z_Fatt_Target_Famiglia__c + ' aggiungo ' + rigaWrGroups.nettoIQ);
                                            rigaTT.Z_Fatt_Target_Famiglia__c += rigaWrGroups.nettoIQ;
                                            rigaTT.Z_NettospecMF__c = rigaTT.Z_Fatt_Target_Famiglia__c;
                                           // System.debug('idOliFattTargetMap insert 4 ' + rigaWrGroups.idWr);
                                            idOliFattTargetMap.put(rigaWrGroups.idWr,rigaWrGroups.nettoIQ); //BICSWITCHON POC4 calcolo venduto


                                        } else {
                                            Trattativa__c ttNPNGruppo = generaTrattativaCustom(opty, rigaWrGroups, accountsMap, uKTrattativaNPN, 'Famiglia', true,mapTratPromozione.get(uKTrattativaNPN));

                                            //Z_Righe_MDN__c rigaTTgroup = generaRigaCustom(rigaWrGroups, idQtaMinProduct, idQtaProduct, idNomeProduct, 'NPNG');
                                            Z_Righe_MDN__c rigaTTgroup = generaRigaCustom(rigaWrGroups, productsMap, 'NPNG');

                                           // System.debug('creazione riga mdn 2 ' + rigaTTgroup.Name);
                                            List<Z_Righe_MDN__c> righeGroupList = new List<Z_Righe_MDN__c>();
                                            righeGroupList.add(rigaTTgroup);
                                            mappaTTrigheTT.put(ttNPNGruppo, righeGroupList);

                                        }
                                    }
                                }
                            }
                        }

                        //BICSWITCHON POC4 calcolo venduto
                        if(idOliFattTargetMap.size()>0){
                            String pesoFatturatoTarget = '';
                            for(Id oliId : idOliFattTargetMap.keySet()){
                                Decimal pesoRiga = (idOliFattTargetMap.get(oliId)/rigaTT.Z_Fatt_Target_Famiglia__c).setScale(2);
                                pesoFatturatoTarget += ''+oliId+'|'+pesoRiga+';';
                            }
                           // System.debug('idOliFattTargetMap peso ' + pesoFatturatoTarget);
                            rigaTT.PesoFatturatoTarget__c = pesoFatturatoTarget; //BICSWITCHON POC4 calcolo venduto
                        }

                        righeTTList.add(rigaTT);

                        countRows++;
                        if (!processedRows.contains(rigaWr.prodottoId + '' + rigaWr.ggId)) {
                           // System.debug('aggiungo 1');
                            processedRows.add(rigaWr.prodottoId + '' + rigaWr.ggId);
                        }
                    }

                }

               // System.debug('TRATTATIVA ' + ttNPN);
               // System.debug('RIGHE TRATTATIVA ' + righeTTList);
                if (String.isNotBlank(ttNPN.Descrizione__c) && righeTTList.size()>0)
                    mappaTTrigheTT.put(ttNPN, righeTTList);
            }
        }

       // System.debug('BS_GeneraTrattativa - generaTrattative: mappaTTrigheTT PN+NPN+NegArt ' + mappaTTrigheTT);
        return mappaTTrigheTT;
    }


    public static RigaWrapper processaRiga(RigaWrapper riga) {
        
        String debugPrefix = '### '+className+'.processaRiga ';
        
        // System.debug('BS_GeneraTrattativa processaRiga START- ' + riga.prodottoName + ', isPN ' + riga.isPN);

        riga.scontoGG = riga.scontoGG != null ? riga.scontoGG : 0;
        riga.nettoIQ = riga.nettoIQ != null ? riga.nettoIQ : 0;
        riga.scontoFinale = riga.scontoFinale != null ? riga.scontoFinale : 0;
        riga.scontoBase = riga.scontoBase != null ? riga.scontoBase : 0;
        riga.fasciaGG = riga.fasciaGG != null ? riga.fasciaGG : 0;
        riga.listinoGG = riga.listinoGG != null ? riga.listinoGG : 0;
        riga.margineGG = riga.margineGG != null ? riga.margineGG : 0;
        riga.scontoFidelizzazione = riga.scontoFidelizzazione != null ? riga.scontoFidelizzazione : 0; /*BICSWITCHON POC3 fidelizzazione*/


        riga.scontoExtra = (1 - (1 - (riga.scontoFinale / 100)) / (1 - (riga.scontoBase / 100))) * 100;
        Decimal myRecupero = 0;
        if (!riga.tipoTrattativa.equals('11')) {
            if (/*!riga.isPN && BICSWITCHON*/ riga.tipoTrattativa != null && riga.tipoTrattativa != '10') {
               // System.debug('BS_GeneraTrattativa processaRiga - riga ' +riga);
                if (riga.tipoTrattativa.equals('01')) {
                    /*BICSWITCHON POC3 fidelizzazione START*/
                    /*Decimal scontoBaseGG = riga.listinogg*((1-(riga.scontogg/100))*100);

                   // System.debug('processaRiga scontoBaseGG ' + scontoBaseGG + ' riga.scontoFinale ' + riga.scontoFinale + ' riga.scontoFidelizzazione ' + riga.scontoFidelizzazione);
                    if(riga.scontoFidelizzazione!=null){
                        myRecupero = (scontoBaseGG * ((riga.scontoFinale/100) - (riga.scontoFidelizzazione/100)) / (1 - (riga.scontoFidelizzazione/100))).setScale(4);
                    } else {
                        myRecupero = scontoBaseGG*(riga.scontoExtra/100);
                    }*/
                    /*BICSWITCHON POC3 fidelizzazione END*/
                }else if (riga.tipoTrattativa.equals('08')) {
                    myRecupero = riga.nettoIQ * ((1 - (riga.scontoBase / 100)) / (1 - (riga.scontoFinale / 100))) * (riga.scontoExtra / 100);
                } else if (riga.tipoTrattativa.equals('12')) {
                    if (riga.prodottoRTName.equalsIgnoreCase('Articolo')) {
                        //recStimOut = (quantTarget * prezzoRR)*((scontoDem/100) -(scontoBase/100));
                        //myRecupero = riga.qta * riga.unitPrice;
                        Decimal priceUnit = riga.unitPrice;
                        if(riga.realQta!=null && riga.qta!=riga.realQta){
                            priceUnit = (riga.unitPrice/riga.realQta)*riga.qta;
                        }
                        myRecupero = priceUnit*((riga.scontoFinale / 100) - (riga.scontoBase / 100));
                    } else {
                        //myRecupero = (riga.nettoIQ /(1-(riga.scontoFinale/100)))*((riga.scontoFinale/100) - (riga.sconto1!=null?riga.sconto1:0/100));

                        //BICSWITCHON  nuovo recupero
                        //System.debug('Pre recupero '+ riga.ScontoVD1 +' - ' + riga.ScontoVD2 +' - ' + riga.ScontoVD3 +' - ' + riga.scontoFinale +' - ' + riga.nettoIQ);

                        /*
                       // System.debug(' ScontoVD1 ' + riga.ScontoVD1 + ' ScontoVD2 ' + riga.ScontoVD2 + ' ScontoVD3 ' + riga.ScontoVD3);
                        Decimal scontoAnagrafica = ((1 - (1 - (riga.ScontoVD1 != null ? riga.ScontoVD1 / 100 : 0)) * (1 - (riga.ScontoVD2 != null ? riga.ScontoVD2 / 100 : 0)) * (1 - (riga.ScontoVD3 != null ? riga.ScontoVD3 / 100 : 0))) * 100).setScale(2);
                        myRecupero = riga.nettoIQ * (riga.scontoFinale - scontoAnagrafica);

                        */
                        /*

                         Sconto di anagrafica = (1-Sconto1)*(1-Sconto2)*(1-Sconto3)
                         Recupero = Valore a listino * (Sconto Finale - Sconto anagrafica)
                         */

                       // System.debug('BS_GeneraTrattativa processaRiga riga.ScontoVD1 ' + riga.ScontoVD1 + ' riga.ScontoVD2 ' + riga.ScontoVD2 + ' riga.ScontoVD3 ' + riga.ScontoVD3);

                        Decimal scontoAnagrafica = (1-(((1 - (riga.ScontoVD1 != null ? riga.ScontoVD1 : 0)) * (1 - (riga.ScontoVD2 != null ? riga.ScontoVD2: 0)) * (1 - (riga.ScontoVD3 != null ? riga.ScontoVD3 : 0))))).setScale(2);


                       // System.debug('BS_GeneraTrattativa processaRiga riga.nettoIQ ' +riga.nettoIQ + '  riga.scontoFinale ' + riga.scontoFinale + 'scontoAnagrafica ' + scontoAnagrafica );

                        //myRecupero = riga.nettoIQ * (riga.scontoFinale - scontoAnagrafica);

                        myRecupero = (riga.nettoIQ/(1-riga.scontoFinale/100)) * ((riga.scontoFinale/100) - (riga.scontoBase/100));

                        //System.debug('Post recupero ' + myRecupero + ' - ' + riga.scontoFinale);

                        // capire se vale per tutti i calcoli recupero o solo per 08
                        //myRecupero =  (((riga.unitPrice*riga.qta)*(1-((riga.scontoVD1!=null?riga.scontoVD1:0)/100)))-riga.nettoIQ).setScale(4);
                    }
                } else if (riga.prodottoRTName.equalsIgnoreCase('Articolo')) {

                    Decimal priceUnit = riga.unitPrice;
                    if(riga.realQta!=null && riga.qta!=riga.realQta){
                        priceUnit = (riga.unitPrice/riga.realQta)*riga.qta;
                    }

                    Decimal costoGGstim = priceUnit * (1 - (riga.fasciaGG / 100)) * (1 - (riga.scontoGG / 100));
                    if (riga.tipoTrattativa.equals('09')) {
                        costoGGstim = riga.listinoGG * (1 - (riga.scontoGG / 100));
                    }

                    Decimal costoGGstimFam = ((riga.nettoIQ / (1 - (riga.scontoFinale / 100))) * (1 - (riga.fasciaSottogruppoGG / 100))) * (1 - ((riga.scontoGG) / 100));
                    //Decimal marginalRivisto = riga.nettoIQ > 0 ? (riga.nettoIQ - costoGGstimFam) / riga.nettoIQ : 0;BICSWITCHON
                    Decimal marginalRivisto =  1-((1-riga.fasciaSottogruppoGG/100)*(1-riga.scontoGG/100)/(1-riga.scontoBase/100));

                    //myRecupero =  costoGGstim-((riga.scontofinale/100)*(1-marginalRivisto));
                    MyRecupero = costoGGstimFam - riga.nettoIQ*(1-marginalRivisto);
                    //MyRecupero = costoGGstimFam * (riga.scontoExtra / 100);
                   // System.debug(' genera trattativa ' + riga.nettoIQ +' ' + riga.scontoFinale + ' '+ riga.fasciaSottogruppoGG +' '+ riga.scontoGG +' ' + riga.scontoExtra);
                } else if (riga.isQMC) {
                    System.debug('MRicotta test riga.nettoIQ' + riga.nettoIQ + ' riga.scontoFinale ' + riga.scontoFinale);
                    myRecupero = riga.nettoIQ * (riga.scontoFinale / 100);
                } else {
                   // System.debug('BS_GeneraTrattativa processaRiga calcoli else: nettoIQ ' + riga.nettoIQ + ' scontoFinale ' + riga.scontoFinale + ' fasciaGG ' + riga.fasciaGG + ' scontoGG ' + riga.scontoGG);

                    Decimal costoGGstimFam = (((riga.nettoIQ / (1 - (riga.scontoFinale / 100))) * (1 - (riga.fasciaGG / 100))) * (1 - (riga.scontoGG / 100))).setScale(4);

                    Decimal marginalRivisto = (riga.nettoIQ > 0 ? (riga.nettoIQ - costoGGstimFam) / riga.nettoIQ : 0).setScale(4);

                   // System.debug('BS_GeneraTrattativa processaRiga calcoli else: costoGGstimFam ' + costoGGstimFam + ' marginalRivisto ' + marginalRivisto);

                    //myRecupero = costoGGstimFam-(riga.nettoIQ*(1-marginalRivisto));
                    myRecupero = costoGGstimFam * (riga.scontoExtra / 100);
                }
            } else {
               // System.debug(' test ' + riga.listinoGG +' ' + riga.scontoGG + ' '+ riga.nettoIQ +' '+ riga.margineGG );
                if (riga.listinoGG > 0) {
                    myRecupero = (((riga.listinoGG * (1 - (riga.scontoGG / 100))) - riga.nettoIQ * (1 - (riga.margineGG / 100)))).setScale(4);
                   // System.debug(' genera trattativa ' + riga.listinoGG +' ' + riga.scontoGG + ' '+ riga.nettoIQ +' '+ riga.margineGG );
                    //myRecupero = (((riga.listinoGG *(1- (riga.scontoGG/100) )) -riga.nettoIQ/(1-(riga.margineGG/100)))*riga.qta).setScale(4);
                }

            }
        }
       // System.debug('BS_GeneraTrattativa processaRiga - myRecupero ' + myRecupero);
        riga.recupero = myRecupero;
        /*BICSWITCHON POC3 fidelizzazione START*/
        /*if (riga.tipoTrattativa.equals('01')) {
            riga.recuperoEditable = myRecupero;
        }*/
        
        system.debug(debugPrefix+'riga '+riga);
        
        /*BICSWITCHON POC3 fidelizzazione START*/
        return riga;
    }

    @AuraEnabled
    public static List<RigaWrapper> calcolaRighe(String righeListPN, String righeListNPN, Opportunity opty) {
       // System.debug('BS_GeneraTrattativa - calcolaRighe: before DESERIALIZE righeListPN ' + righeListPN + ' righeListNPN ' + righeListNPN + ' opty ' + opty);
        List<RigaWrapper> righePNList = new List<RigaWrapper> ();
        List<RigaWrapper> righeNPNList = new List<RigaWrapper> ();
        if (String.isNotBlank(righeListPN) && righeListPN != '[]')
            righePNList = (List<RigaWrapper>) JSON.deserialize(righeListPN, List<RigaWrapper>.Class);

        if (String.isNotBlank(righeListNPN) && righeListNPN != '[]')
            righeNPNList = (List<RigaWrapper>) JSON.deserialize(righeListNPN, List<RigaWrapper>.Class);


        for (RigaWrapper riga : righePNList) {
            riga = processaRiga(riga);
        }

        for (RigaWrapper riga : righeNPNList) {
            riga = processaRiga(riga);
        }
        righePNList.addAll(righeNPNList);

       // System.debug('BS_GeneraTrattativa calcolaRighe returnList ' + righePNList);
        return righePNList;
    }

    /*
Salvataggio trattative e righe mdn dopo la configurazione delle informazioni di testata
*/

    @AuraEnabled
    public static List<Trattativa__c> salvaTrattative(List<Trattativa__c> trattativeList, List<Z_Righe_MDN__c> righeTrattativeList, Opportunity opty) {
        List<Trattativa__c> tratList = new List<Trattativa__c>();
        try {
           // System.debug('BS_GeneraTrattativa - salvaTrattative: trattativeList ' + trattativeList + ' righeTrattativeList ' + righeTrattativeList + ' opty ' + opty);
            String recordTypeIdBozza = '';
            List<RecordType> rtList = [SELECT Id FROM RecordType WHERE SobjectType = 'Trattativa__c' AND DeveloperName = 'Bozza' LIMIT 1];
            if (rtList.size() > 0) {
                recordTypeIdBozza = rtList[0].Id;
            }

            //
            Map<String, Trattativa__c> retrieveWhatTrattativaMap = new Map<String, Trattativa__c>();


            List<Z_Righe_MDN__c> righeList = new List<Z_Righe_MDN__c>();

            DateTime myDateTime = DateTime.now();
            Integer count = 0;
            Set<String> extIdListSet = new Set<String>();
            List<String> myList4Approval = new List<String>();

            List<Trattativa__c> trattativeOpty = [SELECT Id, Periodo_Dal__c, Periodo_Al__c, GG_Punto_Vendita__c, (SELECT Id,Z_Prodotto__c FROM Righe_MDN__r)  FROM Trattativa__c WHERE Opportunita__c = :opty.Id AND Fase__c != '08' AND Fase__c != '06'];
            Map<Id, List<Trattativa__c>> mapTrattativeOpty = new Map<Id, List<Trattativa__c>>();
            for(Trattativa__c trat : trattativeOpty){
                List<Trattativa__c> listaTrat = mapTrattativeOpty.get(trat.GG_Punto_Vendita__c) != null ? mapTrattativeOpty.get(trat.GG_Punto_Vendita__c) : new List<Trattativa__c>();
                listaTrat.add(trat);
                mapTrattativeOpty.put(trat.GG_Punto_Vendita__c, listaTrat);
            }
            List<String> trattativeSovrapposte = new List<String>();//BICSWITCHON POC3
            Set<Id> oliIdSet = new Set<Id>();
            for (Trattativa__c trat : trattativeList) {
                String extId = trat.GG_Punto_Vendita__c + trat.Tipo_Trattativa__c + trat.Modalita_Recupero__c;
                Integer countInterno = 0;
                String myExtId = '';
               // System.debug('Sono nella trattativa! ');
                List<Z_Righe_MDN__c> righeInterneList = new List<Z_Righe_MDN__c>();//BICSWITCHON POC3
                for (Z_Righe_MDN__c riga : righeTrattativeList) {
                   // System.debug('Debug id: trattativa=' + trat.Id + ' riga.trattativaId ' + riga.Trattativa__c + ' count ' + count);

                    if (String.valueOf(riga.Trattativa__c) == String.valueOf(count)) {
                        if (countInterno == 0)
                            extId += riga.Z_Sconto__c;
                        Z_Righe_MDN__c newRiga = riga.clone(false, true);
                        myExtId = String.valueOf(myDateTime) + extId + count;
                        newRiga.ExtId4GeneraTrattative__c = myExtId;
                       // System.debug('testiamo '+newRiga);
                        righeList.add(newRiga);
                        righeInterneList.add(newRiga);//BICSWITCHON POC3
                       // System.debug('salvaTrattative creo riga con ext id ' + newRiga.ExtId4GeneraTrattative__c);

                    }
                    countInterno++;
                }

                Trattativa__c newT = trat;
                newT.Id = null;
                newT.ExtId4GeneraTrattative__c = myExtId;
                newT.Canale__c = 'Sell out';
                newT.RecordTypeId = recordTypeIdBozza;
                if (String.isBlank(newT.Descrizione__c)) {
                    //MARINELLI BICSWT-1480 - TRATTATIVE - Generazione Trattativa Nome trattativa supera lunghezza campo di 120 Caratteri
                    String descrizioneString = opty.Name;
                    if(descrizioneString.length()>120){descrizioneString = descrizioneString.substring(0, 120);}
                    newT.Descrizione__c = descrizioneString;
                }
                if (trat.Fase__c == 'noApp') {
                    newT.Fase__c = '03';
                } else {
                    myList4Approval.add(myExtId);
                }

                //BICSWITCHON POC3
                if(opty.RecordTypeDevName__c == 'Cliente'){
                    List<Trattativa__c> listaTrat = mapTrattativeOpty.get(trat.GG_Punto_Vendita__c);
                    Boolean sovrapposta = false;
                    if(listaTrat!=null){
                        for(Trattativa__c tratOpty : listaTrat){
                            if((tratOpty.Periodo_Dal__c <= trat.Periodo_Dal__c && tratOpty.Periodo_Al__c >= trat.Periodo_Dal__c) || (tratOpty.Periodo_Dal__c <= trat.Periodo_Al__c && tratOpty.Periodo_Al__c >= trat.Periodo_Al__c)){
                                for(Z_Righe_MDN__c newRigaMDN : righeInterneList){
                                    for(Z_Righe_MDN__c rigaMDN : tratOpty.Righe_MDN__r){
                                        if(newRigaMDN.Z_Prodotto__c == rigaMDN.Z_Prodotto__c){
                                            sovrapposta = true;
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if(sovrapposta){
                        trattativeSovrapposte.add(trat.Descrizione__c);
                    }
                }

                tratList.add(newT);
                extIdListSet.add(newT.ExtId4GeneraTrattative__c);
                count++;
               // System.debug('trattativa ' + newT.Canale__c + ' ' + newT.Tipo_Trattativa__c + ' ' + newT.Modalita_Recupero__c);
               // System.debug('salvaTrattative creo trattativa con ext id ' + newT.ExtId4GeneraTrattative__c);
            }
            //BICSWITCHON POC3
            if(trattativeSovrapposte.size()>0){
                String erroreSovrapposizione = Label.SovrapposizioneTrattative;
                for(String st : trattativeSovrapposte){
                    erroreSovrapposizione += '\n'+st;
                }
                throw new AuraHandledException(erroreSovrapposizione);
            }

            //29/05/2023:ABorsani:added for BICSWT-1567 TRATTATIVA - Esportazione trattativa tipo 01 MR01 e MR05
            system.debug('### '+className+'.salvaTrattative '+tratList);
            //
            insert tratList;

            //BICSWITCHON 22/07/2020 implementato motivo del contributo da rispalmare sulle righe MDN
            List<Trattativa__c> retrieveTrattativeList = [SELECT Id, ExtId4GeneraTrattative__c, Motivo_del_contributo__c, Tipo_Trattativa__c FROM Trattativa__c WHERE ExtId4GeneraTrattative__c in:extIdListSet];

            Set<Id> productIdSet = new Set<Id>();
            Map<Id,String> trattativaTipoTrattativaMap = new  Map<Id,String>();

            for (Trattativa__c trattativa : retrieveTrattativeList) {
                for (Z_Righe_MDN__c riga : righeList) {
                    if (riga.ExtId4GeneraTrattative__c == trattativa.ExtId4GeneraTrattative__c) {
                        trattativaTipoTrattativaMap.put(trattativa.Id,trattativa.Tipo_Trattativa__c);
                        riga.Trattativa__c = trattativa.Id;
                        //BICSWITCHON 22/07/2020 implementato motivo del contributo da rispalmare sulle righe MDN
                        riga.Z_NC_Oneshot__c = trattativa.Motivo_del_contributo__c;
                    }
                    productIdSet.add(riga.Z_Prodotto__c);
                }

            }

            insert righeList;

            Set<Id> trattativeIdSet = new Set<Id>();
            for (Trattativa__c t : tratList) {
                trattativeIdSet.add(t.Id);
            }

            List<Trattativa__c> trattativaListApproval = [
                    SELECT ExtId4GeneraTrattative__c,Id
                    FROM Trattativa__c
                    WHERE id in :trattativeIdSet
            ];

            List<Trattativa__c> sendTrattativeToApproval = new List<Trattativa__c>();
            Set<Id> setTrattativeToApproval = new Set<Id>();
            for (Trattativa__c tratt : trattativaListApproval) {
                for (String myExtId : myList4Approval) {
                    //System.debug('myExtId '  +  myExtId + '  GENERA TRAT '+ tratt.ExtId4GeneraTrattative__c);
                    if (tratt.ExtId4GeneraTrattative__c == myExtId) {
                        sendTrattativeToApproval.add(tratt);
                        setTrattativeToApproval.add(tratt.Id);
                    }
                }
            }

            Map<String, String> mapTipoTrattativa = new Map<String, String>();
            Schema.DescribeFieldResult fieldResult1 = Trattativa__c.Tipo_Trattativa__c.getDescribe();
            List<Schema.PicklistEntry> ple1 = fieldResult1.getPicklistValues();
            for (Schema.PicklistEntry a : ple1) {
                mapTipoTrattativa.put(a.getValue(), a.getLabel());
            }
            Map<String, String> mapModalitaRecupero = new Map<String, String>();
            Schema.DescribeFieldResult fieldResult2 = Trattativa__c.Modalita_Recupero__c.getDescribe();
            List<Schema.PicklistEntry> ple2 = fieldResult2.getPicklistValues();
            for (Schema.PicklistEntry a : ple2) {
                mapModalitaRecupero.put(a.getValue(), a.getLabel());
            }

            Set<String> nameTrattative = new Set<String>();
            List<Z_Righe_MDN__c> righeMDN = [SELECT Id,Trattativa__c,Trattativa__r.Tipo_Trattativa__c,Trattativa__r.Modalita_Recupero__c,Promozione__c,Promozione__r.EndDate,Promozione__r.IsActive,Promozione__r.Status FROM Z_Righe_MDN__c where Id IN :righeList AND Promozione__c != NULL AND (Promozione__r.EndDate < TODAY OR Promozione__r.IsActive = FALSE OR Promozione__r.Status != 'Aperta')];
            if (righeMDN.size() > 0) {
                for (Z_Righe_MDN__c row : righeMDN) {
                    if (setTrattativeToApproval.contains(row.Trattativa__c)) {
                        nameTrattative.add(mapTipoTrattativa.get(row.Trattativa__r.Tipo_Trattativa__c) + ' - ' + mapModalitaRecupero.get(row.Trattativa__r.Modalita_Recupero__c));
                    }
                }
            }
            if (nameTrattative.size() > 0) {
                String error = Label.Campagna_non_valida + '<br/>';
                for (String s : nameTrattative) {
                    error += s + '<br/>';
                }
                error += Label.Deselezionare_per_Proseguire;
                throw new aurahandledException(error);
            }

            if (setTrattativeToApproval.size() > 0) {
                //String returnValue = UtilTrattativa.approvaList(sendTrattativeToApproval);
                UtilTrattativa.approvaSetList(setTrattativeToApproval);

            }



           // System.debug('BS_GeneraTrattativa - righeList ' + righeList);
            List<OpportunityLineItem> oliList = [SELECT Id, OliByPrev__c, Product2Id FROM OpportunityLineItem WHERE OpportunityId = :opty.Id AND Product2Id in :productIdSet];
            for (OpportunityLineItem oli : oliList) {
                for (Z_Righe_MDN__c riga : righeList) {
                    if (oli.Product2Id == riga.Z_Prodotto__c && trattativaTipoTrattativaMap.get(riga.Trattativa__c)!='01') {
                        oli.ScontoBase__c = riga.Z_Sconto_Base__c;
                    }

                    if(String.isNotBlank(riga.PesoFatturatoTarget__c)){
                        List<String> pesoOliMapList = riga.PesoFatturatoTarget__c.split(';');
                        for(String pesoOliMap : pesoOliMapList) {
                            Id oliId = pesoOliMap.SubStringBefore('|');
                            if(oliId==oli.Id){
                                oli.Erogata_Trattativa__c=true;//BICSWITCHON POC3
                            }
                        }
                    }
                }



            }
           // System.debug('BS_GeneraTrattativa - oliList ' + oliList);
            update oliList;

            if(opty.RecordTypeDevName__c == 'Vendita_al_banco'){//BICSWITCHON POC4 Vendita al banco
                opty.StageName = 'Chiusa';
                opty.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Vendita_al_banco_chiusa').getRecordTypeId();
                update opty;
            }
            if(opty.RecordTypeDevName__c == 'Promo'){//BICSWITCHON POC4 Promo
                opty.StageName = 'Chiusa';
                opty.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Promo_Chiusa').getRecordTypeId();
                update opty;
            }




        } catch (DMLException e) {
           // System.debug('errore ' + e.getMessage());
            String errorMessage = e.getMessage();
            Integer occurence;
            if (e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')) {
               // System.debug('errore con FIELD_CUSTOM_VALIDATION_EXCEPTION');

                if (e.getMessage().startsWith('FIELD_CUSTOM_VALIDATION_EXCEPTION')) {
                    occurence = errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34;
                    errorMessage = errorMessage.mid(occurence, errorMessage.length());
                   // System.debug('errorMessage 1 ' + errorMessage);
                    occurence = errorMessage.lastIndexOf(':');
                    errorMessage = errorMessage.mid(0, occurence);
                   // System.debug('errorMessage 2 ' + errorMessage);
                } else {
                    errorMessage = errorMessage.split('FIELD_CUSTOM_VALIDATION_EXCEPTION')[1];
                    errorMessage = errorMessage.substring(1, errorMessage.length());
                    //// System.debug(errorMessage.substring(1, errorMessage.length()-1));
                }
                /* occurence = errorMessage.indexOf('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34;

                // System.debug('occurence ' + occurence);
                 errorMessage = errorMessage.mid(occurence, errorMessage.length());
                // System.debug('errorMessage 1 ' + errorMessage);
                 occurence = errorMessage.lastIndexOf(':');
                 errorMessage = errorMessage.mid(0, occurence);*/
               // System.debug('errorMessage 2 ' + errorMessage);


            } if (e.getMessage().contains('INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, insufficient access rights on cross-reference id:')) {//BICSWITCHON POC4 Segnalazione 132
               // System.debug('errore con INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, insufficient access rights on cross-reference id:');
                List<String> listError = e.getMessage().split('INSUFFICIENT_ACCESS_ON_CROSS_REFERENCE_ENTITY, insufficient access rights on cross-reference id: ');
                Id idObj = listError[1].split(':')[0];
                SObject typeObj = idObj.getSObjectType().newSObject();

                if(typeObj instanceof Campaign){
                    errorMessage = Label.NessunAccessoAllaCampagna;
                }else{
                    errorMessage = e.getMessage();
                }

            } else {
                errorMessage = e.getMessage();
               // System.debug('errorMessage else ' + errorMessage);
            }

            throw new aurahandledException(errorMessage);

        }


        return tratList;
    }

    @AuraEnabled
    public static Map<String, String> popolaProdottoName(List<String> prodottiIdList) {
        Map<String, String> returnMappa = new Map<String, String>();
        List<Product2> prodottiList = [SELECT Id, Name FROM Product2 WHERE Id in :prodottiIdList];
        for (Product2 prod : prodottiList) {
            returnMappa.put(prod.Id, prod.Name);
        }
        return returnMappa;
    }


    //BICSWITCHON
    @AuraEnabled
    public static Boolean disattivaCumulare(String idSedeInvio){
        List<Account> listAccounts = [SELECT Id, Z_MacroCat__c,Z_Stato_Fatt__c FROM Account WHERE Id =:idSedeInvio];
        Boolean disable = false;
        if(listAccounts!=null && listAccounts.size()>0){
            Utility__c utility = Utility__c.getInstance();
            if(utility.Macrocategorie__c.contains(listAccounts[0].Z_MacroCat__c) && listAccounts[0].Z_Stato_Fatt__c==false ){
                disable=true;
            }
        } 

        return disable;
    }


    /*public class retrievePicklistValueofRecordType(){
        public String objectName{get;set;}
        public String recordTypeName{get;set;}
        public String fieldName{get;set;}
        public List<String> listofValue{get;set;}
        public retrievePicklistValueofRecordType() {
            objectName = '';
            recordTypeName ='';
            fieldName ='';
            listofValue = new List<String>();
        }
        public void retrieveValue(){
            listofValue=MetadataServiceExamples.getDependentPicklistValuesByRecordType(objectName,recordTypeName,fieldName);
        }
    }*/
}