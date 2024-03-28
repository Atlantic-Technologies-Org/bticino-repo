/**
*   Autore:         Emanuele Martini
*   Data:           19 Aprile 2010
*   Modifiche:      02/04/2019 MRigamonti Porting Lightning/Trattativa__c
*   Test classes:   Test_CodiciOmaggio_Master
*
**/
public class CumulaNotaCredito {
    
    //21/02/2022:ABorsani:added for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
    static String className = CumulaNotaCredito.class.getName();
    //
    
    String idTrattativa;
    List<Trattativa__c> trat;
    
    public Boolean  blockButton             { get; set; }
    public Double   impTotNC                { get; set; }
    public String   coloreTrattativaScuro   { get; set; }
    public String   coloreiconaTrattativa   { get; set; }
    public String   iconaTrattativa         { get; set; }
    public String   sedeErogazione          { get; set; } //BICSWITCHON
    public Boolean  checkAllValue           { get; set; } //BICSWITCHON
    
    public Trattativa__c    currTrat        { get; set; }
    public List<CheckTrattativa> checkTrat  { get; set; }
    

    public CumulaNotaCredito(){
        
        try {
            Boolean all = ApexPages.currentPage().getParameters().get('all') != null ? true : false;//BICSWITCHON
            checkAllValue = all;//BICSWITCHON false
            coloreTrattativaScuro = Cost.coloreTrattativaScuro; 
            coloreiconaTrattativa = Cost.coloreiconaTrattativa;
            iconaTrattativa = Cost.iconaTrattativa;

            User currUser = [   SELECT  Z_Disable_Erog_NC__c, Profile.Name
                                FROM    User
                                WHERE   id = :UserInfo.getUserId()
                                LIMIT   1];
            
            idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');
            
            currTrat = [SELECT  Id, Name, GG_Punto_Vendita__c, GG_Punto_Vendita__r.Name, Tipo_Trattativa__c, Modalita_Recupero__c,
                                Erogazione_Terminata__c, Canale__c, Periodo_Al__c, IntegrationFlow__c, Periodo_Dal__c,
                                Sede_Invio_MO_NC__c,
                                Sede_Invio_MO_NC__r.Name,SedeInvio_Full__c,Fatturato_Completato__c/*BICSWITCHON*/
                        FROM    Trattativa__c
                        WHERE   Id = :idTrattativa
                        LIMIT 1];

            if(currTrat.Periodo_Al__c >= System.today() && currTrat.Tipo_Trattativa__c != '05' && currTrat.Tipo_Trattativa__c != '02'){//BICSWITCHON
                SystemMessage.messageWarning(Label.ValiditaNonSuperata);//BICSWITCHON
            }else{

                sedeErogazione = currTrat.SedeInvio_Full__c;//BICSWITCHON

                // Controllo se la trattativa attuale è valida per l'anno in corso
                Date dtToday = Date.today();
                integer currYear = dtToday.year();
                checkTrat = new List<CheckTrattativa>();
                system.debug('in');
                impTotNC = 0;

                //Seleziono tutte le trattative e le relative righe
                
                //BICSWITCHON
                if(currTrat.Tipo_Trattativa__c != '05' && currTrat.Tipo_Trattativa__c != '02'){
    
                    //21/02/2022:ABorsani:added fields Z_Contributo__c, Trattativa__r.Tipo_Trattativa__c,
                    //                      Trattativa__r.Modalita_Recupero__c, Z_Prodotto__r.Product2.Name
                    //                      within nested query on Righe MDN
                    trat = [SELECT  Id, Name, Recupero_effettivo__c, Modalita_Recupero__c, Periodo_Dal__c, Periodo_Al__c,
                                    GG_Punto_Vendita__c, Canale__c, Tipo_Trattativa__c, Fatturato_effettivo__c, Cliente__r.Name,
                                    GG_Punto_Vendita__r.Name, Imp_MO_disp__c,Cliente__r.Z_MacroArea__c,Fatturato_Completato__c/*BICSWITCHON*/,
                                    Owner.Name, Importo_MO_im__c, Sede_Invio_MO_NC__c,
                                    (   SELECT  Id, Z_Rec_Stim_out__c, Z_GG_Rif__c, Z_Contributo__c,
                                                Trattativa__r.Tipo_Trattativa__c, Trattativa__r.Modalita_Recupero__c,
                                                Z_Prodotto__r.Name
                                        FROM    Righe_MDN__r)
                            FROM    Trattativa__c
                            WHERE   Sede_Invio_MO_NC__c = :currTrat.Sede_Invio_MO_NC__c AND
                                    Periodo_Al__c < TODAY AND//BICSWITCHON
                                    Sede_Invio_MO_NC__c != null AND
                                    //Fase__c='Approvata' AND
                                    Fase__c = '05' AND
                                    Modalita_Recupero__c = 'MR02' AND
                                    Tipo_Trattativa__c = :currTrat.Tipo_Trattativa__c AND//BICSWITCHON
                                    //Tipo_Trattativa__c = :Cost.NEGOZIAZIONE_06 AND //BICSWITCHON non controlliamo  tipo trattativa ma da cumulare
                                    Erogazione_Terminata__c = false AND
                                    CALENDAR_YEAR(Periodo_Dal__c) <= :currYear AND
                                    Trattativa_Chiusa__c = false AND
                                    /* BICSWITCHON 27/07/2020 */
                                    Da_cumulare__c = TRUE
                    ];
                }else{
    
                    //21/02/2022:ABorsani:added fields Z_Contributo__c, Trattativa__r.Tipo_Trattativa__c,
                    //                      Trattativa__r.Modalita_Recupero__c, Z_Prodotto__r.Product2.Name
                    //                      within nested query on Righe MDN
                    trat = [SELECT  Id, Name, Recupero_effettivo__c, Modalita_Recupero__c, Periodo_Dal__c, Periodo_Al__c,
                                    GG_Punto_Vendita__c, Canale__c, Tipo_Trattativa__c, Fatturato_effettivo__c, Cliente__r.Name,
                                    GG_Punto_Vendita__r.Name, Imp_MO_disp__c,Cliente__r.Z_MacroArea__c,Fatturato_Completato__c/*BICSWITCHON*/,
                                    Owner.Name, Importo_MO_im__c, Sede_Invio_MO_NC__c,
                                    (   SELECT  Id, Z_Rec_Stim_out__c, Z_GG_Rif__c, Z_Contributo__c,
                                                Trattativa__r.Tipo_Trattativa__c, Trattativa__r.Modalita_Recupero__c,
                                                Z_Prodotto__r.Name
                                        FROM    Righe_MDN__r)
                            FROM    Trattativa__c
                            WHERE   Sede_Invio_MO_NC__c = :currTrat.Sede_Invio_MO_NC__c AND
                                    Sede_Invio_MO_NC__c != null AND
                                    //Fase__c='Approvata' AND
                                    Fase__c = '05' AND
                                    Modalita_Recupero__c = 'MR02' AND
                                    Tipo_Trattativa__c = :currTrat.Tipo_Trattativa__c AND//BICSWITCHON
                                    //Tipo_Trattativa__c = :Cost.NEGOZIAZIONE_06 AND //BICSWITCHON non controlliamo  tipo trattativa ma da cumulare
                                    Erogazione_Terminata__c = false AND
                                    CALENDAR_YEAR(Periodo_Dal__c) <= :currYear AND
                                    Trattativa_Chiusa__c = false AND
                                    /* BICSWITCHON 27/07/2020 */ Da_cumulare__c = TRUE];
                }
                
                Set<Id> tratIdSet = new Set<Id>();
                for (Trattativa__c currTrat : trat) {
                    CheckTrattativa tratCheck = new CheckTrattativa(currTrat);//BICSWITCHON 27/07/2020
                    if (tratCheck.trat.Id == idTrattativa) {                    //BICSWITCHON 27/07/2020
                        tratCheck.check = true;                               //BICSWITCHON 27/07/2020
                    }
                    checkTrat.add(tratCheck);                                 //BICSWITCHON 27/07/2020
                    tratIdSet.add(currTrat.Id);
                }
                if(checkAllValue){
                    processCheckAllChange();
                }


                Map<Id, String> mapIdTipString = new Map<Id, String>();
                List<Trattativa__c> trattList4Name = [SELECT id, toLabel(Tipo_Trattativa__c) FROM Trattativa__c where id in:tratIdSet];
                for (Trattativa__c tr : trattList4Name) {
                    mapIdTipString.put(tr.Id, tr.Tipo_Trattativa__c);

                }
                for (CheckTrattativa ct : checkTrat) {
                    ct.tipotrattativaName = mapIdTipString.get(ct.trat.Id);
                }
                blockButton=false;
                if (currTrat.Periodo_Dal__c.year() <= currYear) {


                    if (!currUser.Z_Disable_Erog_NC__c && (currTrat.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_06 || currTrat.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_01)) {
                        if ((currTrat.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_06 || currTrat.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_01) && currTrat.Modalita_Recupero__c == 'MR02') {
                            if (currTrat.Erogazione_Terminata__c) {
                                //18/10/2011:Aborsani: aggiunta variazione messaggio
                                if (!currTrat.IntegrationFlow__c){
                                    blockButton = true;
                                    SystemMessage.messageWarning(Label.ValiditaNonSuperata);//BICSWITCHON
                                }else{
                                    blockButton = true;
                                    SystemMessage.messageWarning(Label.ChiusaPerSuperamento);//BICSWITCHON
                                }
                            }

                        } else{
                            blockButton = true;
                            SystemMessage.messageWarning(Label.TipoDiversoNotaCredito);//BICSWITCHON
                        }

                    } else {
                        blockButton = true;
                        SystemMessage.messageWarning(Label.UtenteNonAbilitatoErogazione);//BICSWITCHON

                    }

                } else {
                    blockButton = true;
                    SystemMessage.messageWarning(Label.ValiditaPassataoIncorso);//BICSWITCHON

                }
            }
        } catch (Exception e) {
            System.debug('$$$ BIC-Error: ' + e); SystemMessage.controllerError('CumulaNotaCredito', e);
        }
    }

    public PageReference calcImpTotNC(){
        
        impTotNC = 0;
        try{
            
            for (CheckTrattativa currTrat : checkTrat) {
                
                if (currTrat.check){
    
                    //21/02/2022:ABorsani:replaced for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
                    //impTotNC += (currTrat.trat.Recupero_effettivo__c != null ? currTrat.trat.Recupero_effettivo__c : 0);
                    impTotNC += formatDecimal(currTrat.trat.Recupero_effettivo__c);
                    //
                }
            }
        } catch (Exception e) {//BICSWITCHON segnalazioni fase 2
            SystemMessage.controllerError('CumulaNotaCredito', e);
        }
        return null;
    }
    
    //21/02/2022:ABorsani:added for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
    public static Decimal formatDecimal(Decimal dec){
        
        return (dec!=null? dec : 0);
    }
    //

    public PageReference save() {
        
        PageReference page = new PageReference('/' + idTrattativa);
        page.setRedirect(true);

        Savepoint sp = Database.setSavepoint();

        try {
            List<Trattativa__c> trattative = new List<Trattativa__c>();
            List<Z_Fatturato_Periodo__c> fatt = new List<Z_Fatturato_Periodo__c>();

            for (CheckTrattativa curr : checkTrat) {
                if (curr.check) {
                    Trattativa__c t = curr.trat;
                    List<Z_Righe_MDN__c> righe = t.Righe_MDN__r;

                    for (Z_Righe_MDN__c riga : righe) {
                        
                        Z_Fatturato_Periodo__c fp = new Z_Fatturato_Periodo__c(
                                        Z_Righe_MDN__c      =   riga.Id,
                                        Z_Confermato__c     =   true,
                                        Z_GG_appoggio__c    =   riga.Z_GG_Rif__c,
                                        Z_Dal__c            =   t.Periodo_Dal__c,
                                        Z_Al__c             =   t.Periodo_Al__c,
                                        //21/02/2022:ABorsani:replaced Z_Rec_Stim__c for BICSWT-1279 TRATTIVA - Recupero Stimato non corretto verso esic
                                        //Z_Rec_Stim__c       = riga.Z_Rec_Stim_out__c == null ? 0 : riga.Z_Rec_Stim_out__c,
                                        Z_Rec_Stim__c       =   formatDecimal(riga.Z_Rec_Stim_out__c)
                                        //
                        );
                        
                        Date dal = Date.valueOf(fp.Z_Dal__c);
                        Date al = Date.valueOf(fp.Z_Al__c);

                        //il campo seguente è utile durante l'inserimento da inerfacce del fatturato di Sell Out
                        Datetime dal1 = Datetime.newInstance(dal.year(), dal.month(), dal.day());
                        Datetime al1 = Datetime.newInstance(al.year(), al.month(), al.day());
                        fp.Z_Id_esterno__c = dal1.format('yyyyMMdd') + al1.format('yyyyMMdd') + '_' + fp.Z_Righe_MDN__c;

                        System.debug('### '+className+'.save - fp '+fp);
                        fatt.add(fp);
                    }
                    
                    /*Aggiorno il flag erogazione terminata*/
                    t.Erogazione_Terminata__c = true;
                    t.Fatturato_Completato__c = true;//BICSWITCHON
                    System.debug(' trattativa test '+ t.Erogazione_Terminata__c + ' '+ t.Fatturato_Completato__c);
                    trattative.add(t);
                }
            }

            if (trattative != null && trattative.size() > 0) {
                sp = Database.setSavepoint();
                Database.insert(fatt, true);
                Database.update(trattative, true);
            } else {
                SystemMessage.messageWarning('Nessuna trattativa è stata selezionata.');
                page = null;
            }
        } catch (DmlException e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, SystemMessage.getWellFormedMessage(e)));
            System.debug('$$$ BIC - ERROR: ' + SystemMessage.getWellFormedMessage(e));
            page = null;

            if (sp != null)
                Database.rollback(sp);
        } catch (Exception e) {
            SystemMessage.controllerError('CumulaNotaCredito', e);
            page = null;

            if (sp != null)
                Database.rollback(sp);
        }

        return page;
    }

    public PageReference cancel() {
        String idRedirect = ApexPages.currentPage().getParameters().get('idCliente') != null ? ApexPages.currentPage().getParameters().get('idCliente') : idTrattativa;//BICSWITCHON
        PageReference page = new PageReference('/' +idRedirect);// BICSWITCHON idTrattativa
        page.setRedirect(true);
        return page;
    }

    //BICSWITCHON
    public PageReference processCheckAllChange(){

        try{
            for(CheckTrattativa ct : checkTrat){
                ct.check = checkAllValue;
            }
        } catch (Exception e) {//BICSWITCHON segnalazioni fase 2
            SystemMessage.controllerError('CumulaNotaCredito', e);
        }
        return null;
    }

    //BICSWITCHON
    public PageReference processCheckChange(){
        Boolean allChecked = true;
        for(CheckTrattativa ct : checkTrat){
            if(!ct.check){
                allChecked = false;
                break;
            }
        }
        checkAllValue = allChecked;
        return null;
    }
}