/**
* 	Autore:			Emanuele Martini
* 	Data creazione: 22 Aprile 2009
*	Descrizione:	Utilizzata per l'erogazione del MO per trattative 07 e 08 su articolo (pulsante "Eroga Articoli")
*	Modifica:		07/07/2014:ABorsani: aggiunta gestione del peso del MO della singola trattativa sul totale del MO
*					Adattata BICSWTITCH: R.DellAcqua BICSWT-163 Marzo 2019
*					02/04/2019 MRigamonti: Correzioni per cmSelMO_Articoli
**/
global class CodiceMaster_Mod2b {
    private String idTrattativa;

    private Datetime dtOrig;
    private Decimal importoMODisp = 0;

    public String btnLabel { get; set; }
    public String coloreTrattativaChiaro { get; set; }
    public String coloreTrattativaScuro { get; set; }
    public String coloreiconaTrattativa { get; set; }
    public String iconaTrattativa { get; set; }
    public Decimal totImportoMO { get; set; }
    public Decimal selScontoBase { get; set; }

    public Trattativa__c trat { get; set; }
    public List<Z_Righe_MDN__c> righe { get; set; }
    public List<Z_Articoli_MO__c> artPrev { get; set; }
    public List<Z_Articoli_MO__c> artPrev_SoloOmaggio { get; set; }
    public List<Articolo_MO> articoliMO1 { get; set; }
    public List<Articolo_MO> articoliMO2 { get; set; }
    public List<Articolo_MO> articoliMO_Compl { get; set; }
    public List<Z_Articoli_MO__c> finalArticMO { get; set; }

    public String provenienza { get; set; } // aggiunto per tracciare provenienza insert dei codici materiale omaggio
    public CodiceMaster_Mod2b() {
        try {
            selScontoBase = null;
            coloreTrattativaChiaro = Cost.coloreTrattativaChiaro;
            coloreTrattativaScuro = Cost.coloreTrattativaScuro;
            coloreiconaTrattativa = Cost.coloreiconaTrattativa;
            iconaTrattativa = Cost.iconaTrattativa;
            provenienza = '';

            articoliMO_Compl = new List<Articolo_MO>();

            if (ApexPages.currentPage() != null) {
                idTrattativa = ApexPages.currentPage().getParameters().get('idTrattativa');
                provenienza = ApexPages.currentPage().getParameters().get('provenienza');
            }


            List<Trattativa__c> lstTrattative = [
                    SELECT Id, Name, Famiglia_Articolo__c, Recupero_effettivo__c,Importo_MO_im__c,
                            Imp_MO_disp__c, Canale__c, Tipo_Trattativa__c, Fatturato_effettivo__c,Cliente__c, Cliente__r.Name,
                            Sede_Invio_MO_NC__c, Erogazione_Terminata__c, Periodo_Dal__c, systemModStamp
                    FROM Trattativa__c
                    WHERE Id = :idTrattativa
            ];
            if (lstTrattative.size() == 1) {
                trat = lstTrattative[0];
                dtOrig = trat.systemModStamp;

                //Gestione dinamica etichetta bottone erogazione MO
                //BICSWITCHON 24/07/2020
                /*if(trat.Tipo_Trattativa__c==getMDN07())
                    btnLabel = Cost.BtnErogMO_CM;
                else*/
                btnLabel = Cost.BtnErogMO_CF;

                //Controllo se la trattativa attuale è valida per l'anno in corso
                Date dtToday = Date.today();
                integer currYear = dtToday.year();

                if (trat.Periodo_Dal__c.year() <= currYear) {

                    //Verifico, tramite flag sulla testata della trattativa, che vi sia importo sufficiente da erogare
                    if (trat.Erogazione_Terminata__c) {
                        SystemMessage.messageWarning('Materiale omaggio non erogabile. È già stato raggiunto un sufficiente valore di erogato.');
                    } else {
                        totImportoMO = 0;
                        articoliMO1 = new List<Articolo_MO>();
                        articoliMO2 = new List<Articolo_MO>();

                        //Verifico se il livello prodotto della trattativa è articolo
                        if (trat.Famiglia_Articolo__c == Cost.ARTICOLO) {
                            righe = [
                                    SELECT Id, Trattativa__c, Z_Prodotto__c, Z_Prodotto__r.Name, Z_Prodotto__r.ProductCode, Z_Prezzo_RR__c,
                                            Z_Macrofamiglia__r.Z_Sconto_MO__c, Z_Sconto_Base__c, Z_Sconto_GG__c, Z_RiordinoGG__c, Z_Scost_Listini__c
                                    FROM Z_Righe_MDN__c
                                    WHERE Trattativa__c = :idTrattativa
                                    ORDER BY Z_Prodotto__r.ProductCode
                            ];

                            for (Z_Righe_MDN__c riga : righe) {
                                //BICSWT-163 20/3/2019 articoliMO1.add(new Articolo_MO(riga,trat.Z_Tipo_Negoziazione__c));
                                articoliMO1.add(new Articolo_MO(riga, trat.Tipo_Trattativa__c));
                            }
                        }

                        artPrev = [
                                SELECT Z_Righe_MDN__c, Trattativa__c, Z_Sconto_base__c, Name, Z_Prodotto__c, Z_Quantita_Omaggio__c, Z_Prezzo_listino_RR__c,
                                        Z_ScontoMO__c, Z_Codice_Master__c, Z_Sconto_GG__c, Z_Extra_RiordinoGG__c, Z_Articolo_solo_omaggio__c, Z_Quantita__c, Z_Scost_Listini__c
                                FROM Z_Articoli_MO__c
                                WHERE Trattativa__c = :idTrattativa and Z_Articolo_solo_omaggio__c = false and Z_Codice_Master__c = ''
                                ORDER BY Name
                        ];

                        artPrev_SoloOmaggio = [
                                SELECT Z_Righe_MDN__c, Trattativa__c, Z_Sconto_base__c, Name, Z_Prodotto__c, Z_Quantita_Omaggio__c, Z_Prezzo_listino_RR__c,
                                        Z_ScontoMO__c, Z_Codice_Master__c, Z_Sconto_GG__c, Z_Extra_RiordinoGG__c, Z_Articolo_solo_omaggio__c, Z_Quantita__c, Z_Scost_Listini__c
                                FROM Z_Articoli_MO__c
                                WHERE Trattativa__c = :idTrattativa and Z_Articolo_solo_omaggio__c = true and Z_Codice_Master__c = ''
                                ORDER BY Name
                        ];

                        for (Z_Articoli_MO__c riga : artPrev) {
                            articoliMO1.add(new Articolo_MO(riga, trat.Tipo_Trattativa__c));
                        }
                        articoliMO_Compl.addAll(articoliMO1);

                        for (Z_Articoli_MO__c riga : artPrev_SoloOmaggio) {
                            articoliMO2.add(new Articolo_MO(riga, trat.Tipo_Trattativa__c));
                        }
                        articoliMO_Compl.addAll(articoliMO2);

                    } //else if(trat.Erogazione_Terminata__c)

                } else
                        SystemMessage.messageWarning('È possibile erogare le trattative con data di inizio validità nell\'anno in corso o passato');
            }

        } catch (Exception e) {
            SystemMessage.messageError(e);
        }
    }

    /*public String getMDN07(){ return Cost.NEGOZIAZIONE_07;} BICSWITCHON 24/07/2020*/

    public String getMDN08() {
        return Cost.NEGOZIAZIONE_08;
    }

    public PageReference calcola() {

        totImportoMO = 0;
        for (Articolo_MO art : articoliMO_Compl) {
            totImportoMO += art.calcImportoMO();
        }
        System.debug('test eur ' + totImportoMO);
        System.debug('articoliMO_Compl ' + articoliMO_Compl);
        totImportoMO = totImportoMO.setScale(Z_Righe_MDN__c.Z_MOImpegnato__c.getDescribe().getScale());
        return null;
    }

    public Decimal calcolaTolleranza() {

        //Recupero la % di tolleranza per l'erogazione del MO sulla base del codice tipo negoziazione
        Z_MDN__c mdn = [
                SELECT Z_tolleranza_erogazioneMO__c
                FROM Z_MDN__c
                WHERE Z_Codice__c = :trat.Tipo_Trattativa__c
                LIMIT 1
        ];

        //Calcolo la tolleranza effetiva: (%tolleranza*TotMO_Erogabile)/100
        Decimal toll = ((mdn.Z_tolleranza_erogazioneMO__c * (importoMODisp + trat.Importo_MO_im__c)) / 100);

        return toll;
    }

    public PageReference save() {
        system.debug('codiceMaster save');
        PageReference page;
        Savepoint sp;
        try {
            finalArticMO = new List<Z_Articoli_MO__c>();

            //Recupero la data del systemmodstamp sulle trattative
            Trattativa__c reQueryOpp = [
                    SELECT id, SystemModStamp, Importo_MO_im__c, Imp_MO_disp__c,Erogazione_Terminata__c
                    FROM Trattativa__c
                    WHERE id = :idTrattativa
                    FOR UPDATE
            ][0];

            importoMODisp = Util_Decimal.getFieldValue(reQueryOpp.Imp_MO_disp__c);

            //Creo istanza del Codice Master e calcolo l'importo totale
            Z_Codice_Master__c codiceMaster = new Z_Codice_Master__c();
            codiceMaster.Z_Sede_Invio_MO__c = trat.Sede_Invio_MO_NC__c;
            codiceMaster.Provenienza__c = provenienza;
            codiceMaster.Z_Articoli_MO__c = true;
            this.calcola();


            if (!reQueryOpp.Erogazione_Terminata__c) {


                if (totImportoMO != 0) {
                    Decimal tolleranza = this.calcolaTolleranza();
                    //09/02/2016:ABorsani:sostituzione logica
                    //if(totImportoMO<=(trat.Z_MO_Disponibile__c+tolleranza)){
					System.debug('tolleranza ' + tolleranza);
					System.debug('importoMODisp ' + importoMODisp);
					System.debug('totImportoMO ' + totImportoMO);
                    if (totImportoMO <= (importoMODisp + tolleranza)) {

                        codiceMaster.Z_Importo_MO_impegnato__c = totImportoMO;

                        //Blindo la trattativa da future erogazioni nel caso si raggiunga un importo di MO compreso nell'intorno di tolleranza oppure se la trattativa e CF
                        if (((totImportoMO >= importoMODisp - tolleranza && totImportoMO <= importoMODisp + tolleranza)
                                || (importoMODisp - totImportoMO) < 50)) {
                            trat.Erogazione_Terminata__c = true;
                        }

                        sp = Database.setSavepoint();

                        //09/02/2016:ABorsani:commentata simulazione eccezione per test
                        //throw new MyException('');

                        //Aggiorno il valore del MO impegnato sulla testata della trattativa e salvo la modifica sul DB
                        //BICSWT-163 trat.Z_MOimpegnato__c = trat.Z_MOimpegnato__c+totImportoMO;
                        //trat.Imp_MO_disp__c = trat.Imp_MO_disp__c+totImportoMO;
                        update(trat);

                        //Inserisco il Codice Master
                        insert(codiceMaster);

                        //Creo le istanze del legame tra la Trattativa e il Codice Master e la inserisco
                        Z_Codici_Master_Trattative__c legamiCM_Trat =
                                new Z_Codici_Master_Trattative__c(Trattativa__c = trat.Id,
                                        Z_Codice_Master__c = codiceMaster.Id,
                                        Z_Importo__c = totImportoMO,
                                        Z_Peso__c = 100);
                        insert(legamiCM_Trat);

                        //Creo le istanze degli Articoli in MO e le inserisco nel DB
                        for (Articolo_MO art : articoliMO_Compl)
                            if (art.inOmaggio)
                                finalArticMO.add(art.generaArticoloMO(codiceMaster.Id));

                        VariabiliStatiche.runSelMO_Articoli = true;
                        insert(finalArticMO);


                        page = new PageReference('/' + idTrattativa);
                        page.setRedirect(true);

                    } else
                            SystemMessage.messageError('Non è consentito impegnare un valore in Materiale Omaggio superiore all\'importo disponibile.' +
                                    ' Diminuire le quantità da impegnare e verificare che l\'importo totale sia minore/uguale a quello disponibile.');


                } else
                        SystemMessage.messageWarning('L\'importo che si è cercato di impegnare è pari a 0. Ricordarsi di mettere il flag sui prodotti che si desidera impegnare.');
            } else {
                SystemMessage.messageWarning('Materiale omaggio non erogabile. E\' già stato raggiunto un sufficiente valore di erogato.');


            }
        } catch (Exception e) {
            SystemMessage.messageError(e);handleRollback(sp);
        }
        return page;
    }

    public PageReference cancel() {

        PageReference page = new PageReference('/' + idTrattativa);
        page.setRedirect(true);
        return page;
    }

    public static void handleRollback(Savepoint sp) {

        if (sp != null)
            Database.rollback(sp);
    }

    //Metodo che eroga completamente l'importo materiale omaggio disponibile
    webservice static String erogazioneTotale(Id idTrattativa) {

        Savepoint sp;
        String msg;
        try {

            //10/10/2014:ABorsani: aggiunto campo Z_Valido_dal__c
            //BICSWT-163 Opportunity trat = [Select Id, Name, Z_Famiglia_Articolo__c, Z_Recupero_effettivo__c, Z_MOimpegnato__c, Z_MO_Disponibile__c,
            //BICSWT-163							Z_Canale__c, Z_Tipo_Negoziazione__c, Z_Tipo_MDN__c, Z_Fatturato_Effettivo__c, AccountId, Account.Name,
            //BICSWT-163							Z_Sede_Invio_Materiale_Omaggio__c, Z_ErogazioneTerminata__c, Z_Valido_dal__c
            //BICSWT-163                          From Opportunity
            //BICSWT-163                          Where Id=:idTrattativa limit 1];

            Trattativa__c trat = [
                    SELECT Id, Name, Famiglia_Articolo__c, Recupero_effettivo__c, Importo_MO_im__c, Imp_MO_disp__c,
                            Canale__c, Tipo_Trattativa__c, Fatturato_Effettivo__c, Cliente__c, Cliente__r.Name,
                            Sede_Invio_MO_NC__c, Erogazione_Terminata__c, Periodo_Dal__c, Cliente__r.Z_Stato_Fatt__c, DirettaSuCF__c
                    FROM Trattativa__c
                    WHERE Id = :idTrattativa
                    limit 1
            ];

            //10/10/2014:ABorsani:controllo se la trattativa attuale è valida per l'anno in cor
            Date dtToday = Date.today();
            integer currYear = dtToday.year();
            if (trat.Periodo_Dal__c.year() <= currYear) {

                //BICSWT-163 if(!trat.Z_ErogazioneTerminata__c){
                if (!trat.Erogazione_Terminata__c) {
                    //BICSIWTCHON
                    /*if (trat.Tipo_Trattativa__c == '01' && trat.DirettaSuCF__c == true) {
                        msg = 'Per le trattative One Shot su cliente finale effettuare l\'erogazione tramite "Eroga Articoli"';
                    } else { BICSWITCHON 12/12/2020*/
                        //BICSWT-163 if(trat.Z_MO_Disponibile__c!=null && trat.Z_MO_Disponibile__c>0){
                        if (trat.Imp_MO_disp__c != null && trat.Imp_MO_disp__c > 0) {
                            //Creo istanza del Codice Master e calcolo l'importo totale
                            Z_Codice_Master__c codiceMaster = new Z_Codice_Master__c();
                            //BICswt-163 codiceMaster.Z_Sede_Invio_MO__c = trat.Z_Sede_Invio_Materiale_Omaggio__c;
                            codiceMaster.Z_Sede_Invio_MO__c = trat.Sede_Invio_MO_NC__c;

                            codiceMaster.Z_Articoli_MO__c = false;
                            //BICSWT163 codiceMaster.Z_Importo_MO_impegnato__c = trat.Z_MO_Disponibile__c;
                            codiceMaster.Z_Importo_MO_impegnato__c = trat.Imp_MO_disp__c;

                            //Blindo la trattativa da future erogazioni
                            trat.Erogazione_Terminata__c = true;

                            sp = Database.setSavepoint();

                            //Aggiorno il valore del MO impegnato sulla testata della trattativa e salvo la modifica sul DB
                            //BICSWT-163 trat.Z_MOimpegnato__c = (trat.Z_MOimpegnato__c==null?0:trat.Z_MOimpegnato__c)+trat.Z_MO_Disponibile__c;
                            //BICSWT-163 Commentato perchè diventato un campo formula/rollUp
                            //trat.Imp_MO_disp__c = (trat.Imp_MO_disp__c==null?0:trat.Imp_MO_disp__c)+trat.Imp_MO_disp__c;
                            update(trat);

                            //Inserisco il Codice Master
                            insert(codiceMaster);

                            //Creo le istanze del legame tra la Trattativa e il Codice Master e la inserisco
                            Z_Codici_Master_Trattative__c legamiCM_Trat =
                                    new Z_Codici_Master_Trattative__c(Trattativa__c = trat.Id,
                                            Z_Codice_Master__c = codiceMaster.Id,
                                            Z_Importo__c = codiceMaster.Z_Importo_MO_impegnato__c,
                                            //07/07/2014:ABorsani:aggiunto campo
                                            Z_Peso__c = 100);
                            insert(legamiCM_Trat);

                            msg = 'Erogazione completata con successo';
                        } else
                                msg = 'Importo di materiale omaggio pari a 0, impossibile erogare.';
                    /*}BICSWITCHON 12/12/2020*/

                } else
                        msg = 'Materiale omaggio non erogabile. E\' già stato raggiunto un sufficiente valore di erogato.';
            } else
                    msg = 'E\' possibile erogare le trattative con data di inizio validità nell\'anno in corso o passato';

        } catch (Exception e) {
            handleRollback(sp);msg = '' + e;
        }

        return msg;
    }

    public void applyScontoBase() {

        try {

            if (selScontoBase != null && selScontoBase >= 0 && selScontoBase <= 100) {

                //Rilevamento righe selezionate
                boolean sel1 = setDiscount(articoliMO1);
                boolean sel2 = setDiscount(articoliMO2);
                if (sel1 || sel2)
                    calcola(); else
                        SystemMessage.messageWarning('Nessuna riga selezionata');

            } else
                    SystemMessage.messageError('Sconto non valido');

        } catch (Exception e) {
            systemMessage.messageError(e);
        }
    }

    boolean setDiscount(List<Articolo_MO> listArtMO) {

        List<Articolo_MO> retList = new List<Articolo_MO>();
        boolean retVal = false;

        for (Articolo_MO artMO : listArtMO)
            if (artMo.inOmaggio) {
                artMo.scontoBase = selScontoBase;
                artMO.quantita = (artMo.quantita == 0 ? artMO.quantita = 1 : artMo.quantita);
                retVal = true;
            }

        return retVal;
    }

}