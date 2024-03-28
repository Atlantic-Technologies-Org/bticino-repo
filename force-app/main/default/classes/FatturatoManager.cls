/**
* Emanuele Martini
* Data: 31 Marzo 2010
**/

public class FatturatoManager {

    public Trattativa__c            trat        {get; set;}
    public List<Z_Righe_MDN__c>     righe       {get; set;}
    public List<RigheFatturato>     rf          {get; set;}
    public Id                       messageInfo {get; set;}
    public Id                       utenteId    {get; set;}

    public Map<String,String> mappaFase{get; set;}
    public Map<String,String> mappaTipo{get; set;}

    public String   periodo1    {get; set;}
    public String   periodo2    {get; set;}
    public String   periodo3    {get; set;}
    public String   periodo4    {get; set;}
    public String   periodo5    {get; set;}
    public String   periodo6    {get; set;}
    public String   periodo7    {get; set;}
    public String   periodo8    {get; set;}
    public String   periodo9    {get; set;}
    public String   periodo10   {get; set;}
    public String   periodo11   {get; set;}
    public String   periodo12   {get; set;}

    public Boolean   blocConferma1    {get; set;}//BICSWITCHON
    public Boolean   blocConferma2    {get; set;}//BICSWITCHON
    public Boolean   blocConferma3    {get; set;}//BICSWITCHON
    public Boolean   blocConferma4    {get; set;}//BICSWITCHON
    public Boolean   blocConferma5    {get; set;}//BICSWITCHON
    public Boolean   blocConferma6    {get; set;}//BICSWITCHON
    public Boolean   blocConferma7    {get; set;}//BICSWITCHON
    public Boolean   blocConferma8    {get; set;}//BICSWITCHON
    public Boolean   blocConferma9    {get; set;}//BICSWITCHON
    public Boolean   blocConferma10   {get; set;}//BICSWITCHON
    public Boolean   blocConferma11   {get; set;}//BICSWITCHON
    public Boolean   blocConferma12   {get; set;}//BICSWITCHON

    public Decimal  tot1        {get; set;}
    public Decimal  tot2        {get; set;}
    public Decimal  tot3        {get; set;}
    public Decimal  tot4        {get; set;}
    public Decimal  tot5        {get; set;}
    public Decimal  tot6        {get; set;}
    public Decimal  tot7        {get; set;}
    public Decimal  tot8        {get; set;}
    public Decimal  tot9        {get; set;}
    public Decimal  tot10       {get; set;}
    public Decimal  tot11       {get; set;}
    public Decimal  tot12       {get; set;}

    //15/10/2010:ABorsani: totali recupero
    public Double   rec1    {get; set;}
    public Double   rec2    {get; set;}
    public Double   rec3    {get; set;}
    public Double   rec4    {get; set;}
    public Double   rec5    {get; set;}
    public Double   rec6    {get; set;}
    public Double   rec7    {get; set;}
    public Double   rec8    {get; set;}
    public Double   rec9    {get; set;}
    public Double   rec10   {get; set;}
    public Double   rec11   {get; set;}
    public Double   rec12   {get; set;}

    public Double   recTot  {get; set;}
    public Double   fatturatoTotale {get; set;}

    public Boolean  conf1   {get; set;}
    public Boolean  conf2   {get; set;}
    public Boolean  conf3   {get; set;}
    public Boolean  conf4   {get; set;}
    public Boolean  conf5   {get; set;}
    public Boolean  conf6   {get; set;}
    public Boolean  conf7   {get; set;}
    public Boolean  conf8   {get; set;}
    public Boolean  conf9   {get; set;}
    public Boolean  conf10  {get; set;}
    public Boolean  conf11  {get; set;}
    public Boolean  conf12  {get; set;}

    public Boolean  disabilitaConf {get; set;}
    public Boolean  disabilitaButton {get; set;}

    public boolean  showApprovazione       {get;set;}//BICSWITCHON mostrare il bottono Invia in approvazione


    //21/09/2010:ABorsani:aggiunta variabile per mostrare/nascondere il bottone "Salva"
    public boolean  isVisible       {get;set;}
    public boolean  soglia1Superata {get;set;}
    public boolean  insFattCompl    {get;set;}

    //Indica se la trattativa sia una "Consorzi e Gruppi"(01)
    public boolean  isTrattCG       {get;set;}
    public boolean  isScostAppr     {get;set;}

    //01/10/2010:ABorsani: aggiunta variabile per definire fino a quale periodo i fatturati
    // che hanno superato la soglia diventano definitivi
    public Decimal  periodBlock     {get;set;}
    public boolean  hasFattPot      {get;set;}

    public boolean  isOneShot       {get;set;}

    //11/01/2011:ABorsani: aggiunto flag per trattative create da utenti senza Coord e RM
    public boolean  userNoRM        {get;set;}


    //28/01/2011:ABorsani:gestione "inserimento fatturato completato" trattativa
    public boolean fattChanged = false;
    public boolean confChanged = false;

    //02/03/2011:ABorsani: aggiunto flag per gestire visibilità bottone "Calcola"
    public boolean showQuickSave {get;set;}
    public boolean blockButton {get;set;}//BICSWITCHON
    boolean existsFatt;

    String idTratt;

    public static String paramIdTratt = 'idTrattativa';

    public FatturatoManager(ApexPages.StandardController stdCtrl){

        utenteId = UserInfo.getUserId();
        idTratt = stdCtrl.getId();
        disabilitaButton = false;
        List<ProcessInstance> listProcessInstance = [select id,Status from ProcessInstance where TargetObjectId = :idTratt and Status ='Pending'];//BICSWITCHON
        blockButton = listProcessInstance!=null && listProcessInstance.size()>0?true:false;//BICSWITCHON
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Fase__c.getDescribe();
        mappaFase = new Map<String,String>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            mappaFase.put(v.getValue(),v.getLabel());
        }

        fieldResult = Trattativa__c.Tipo_Trattativa__c.getDescribe();
        mappaTipo = new Map<String,String>();
        List<Schema.PicklistEntry> values2 = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values2) {
            mappaTipo.put(v.getValue(),v.getLabel());
        }

        String message = ControlloAbilitazioneProfili.checkProfile(idTratt);
        if(message!=null && message!=''){disabilitaConf = true;}else{disabilitaConf = false;}
        /*if(blockButton) {
            SystemMessage.messageError(Label.ApprovazioneInCorso);
        }*/
    }

    //13/10/2010:ABorsani:creato metodo

    void loadTrattativa(){

        //11/01/2011: ABorsani: aggiunto campi Owner.Z_Coordinatore__c,Owner.Z_Region_Utente__c
        //28/01/2011: ABorsani: aggiunto campo systemmodstamp
        //29/04/2014: ABorsani: aggiunto campo Approvatore_1__c, Approvatore_MKO1__c
        //26/06/2018: ABorsani: sostituzione campo Owner.Z_Region_Utente__c con Owner.Z_Area__c
        trat = [SELECT Id, Name, Numero_Mesi__c,Fase__c,Tipo_Trattativa__c,Soglia_Scost1_Superata__c,
                Fatturato_Target__c, /*TrattativaOneShot__c, BICSWITCHON , il flag non verrà più utilizzato*/ Fatturato_Completato__c,Periodo_Dal__c,
                Z_Approv_scost1__c, ScostamentoPotenziale__c,OwnerId,FatturatoPotenziale__c
                ,UltimoPeriodoScostamento__c,/*MDN_CG_Propagata__c,BICSWITCHON non più in uso*/ CoordinatoreOwner__c, Area_Competenza__c,
                //--> TO ADD//,Owner.Z_Coordinatore__c, Owner.Z_Area__c
                //Owner.Z_Region_Utente__c
                systemmodstamp,Modalita_Recupero__c, Approvatore_1__c, Approvatore_MKO1__c,Fatturato_effettivo__c/*BICSWITCHON*/, Percentuale_Scostamento__c
        FROM Trattativa__c WHERE id=:idTratt];

        if(blockButton) {//BICSWITCHON
            ApexPages.Message[] messages = ApexPages.getMessages();
            for (ApexPages.Message m : messages){
                m = null;
            }
            SystemMessage.messageError(Label.ApprovazioneInCorso);
        }
    }

    void loadRighe(){

        //12/10/2010:ABorsani:aggiunto campi per fatturato potenziale e (Righe MDN)     Z_Recupero_Effettivo__c
        righe = [SELECT Id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c,
                Z_Recupero_Effettivo__c,
        (Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c,
                Z_Fatt_Pot__c, Z_Rec_Pot__c, Z_Recupero_Effettivo__c
        From Righe_fatturato__r order by Z_Dal__c)
        FROM Z_Righe_MDN__c  WHERE Trattativa__c=:trat.Id];


        //02/03/2011:ABorsani: verifico la presenza delle righe di fatturato
        //                  per mostrare o nascondere il bottone "Calcola"
        existsFatt = false;
        for(Z_Righe_MDN__c riga: righe){
            if(!riga.Righe_fatturato__r.isEmpty()){
                existsFatt = true;
                break;
            }
        }
        showQuickSave = (existsFatt? true : false);
        /*
        BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01
        if(!showQuickSave && !righe.isEmpty() && !trat.TrattativaOneShot__c){ SystemMessage.messageWarning('Funzionalità non abilitata per questo stato.');}
        */
        if(!showQuickSave && !righe.isEmpty() && trat.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_01){ SystemMessage.messageWarning('Funzionalità non abilitata per questo stato.');}
    }

    public PageReference quickSave(){

        VariabiliStatiche.isFattPotSave = true;

        //28/01/2011:ABorsani:Verifico un'eventuale variazione della trattativa
        Trattativa__c newOpp=[SELECT Id, systemmodstamp FROM Trattativa__c WHERE Id= :trat.Id FOR Update];

        if(newOpp.SystemModstamp!= trat.SystemModstamp){isVisible = false;VariabiliStatiche.isFattPotSave = false;SystemMessage.messageError('La trattativa ha subito nel frattempo una variazione: si prega di ricaricare la pagina e riprovare.');}
        else{

            If(!bloccaFatturato()){//BICSWITCHON
                //Richiamo il metodo dopo aver premuto "Calcola"
                List<Z_Fatturato_Periodo__c> fatt = righe.get(0).Righe_fatturato__r;
                if(!SalvaFatturati(false)){
                    loadRighe();
                    isVisible = true; //BICSWITCHON
                    mycalcoloTotMese();
                    if(!soglia1Superata){//BICSWITCHON
                        this.caricaPeriodi(false);
                        this.caricaConf();
                        this.rilevaPeriodoBlocco();

                        VariabiliStatiche.isFattPotSave = false;
                        SystemMessage.messageInfo(Label.RicordaDiSalvare);
                        //21/09/2010:ABorsani: rendo visibile il bottone "Salva"
                        //isVisible = true; BICSWITCHON
                    }else{//BICSWITCHON
                        integer fattSize = fatt.size();
 
                        if(fattSize>0)
                            conf1= (fatt[0].Z_Confermato__c );

                        if(fattSize>1)
                            conf2= (fatt[1].Z_Confermato__c );

                        if(fattSize>2)
                            conf3= (fatt[2].Z_Confermato__c );

                        if(fattSize>3)
                            conf4= (fatt[3].Z_Confermato__c );

                        if(fattSize>4)
                            conf5= (fatt[4].Z_Confermato__c );

                        if(fattSize>5)
                            conf6= (fatt[5].Z_Confermato__c );

                        if(fattSize>6)
                            conf7= (fatt[6].Z_Confermato__c );

                        if(fattSize>7)
                            conf8= (fatt[7].Z_Confermato__c );

                        if(fattSize>8)
                            conf9= (fatt[8].Z_Confermato__c );

                        if(fattSize>9)
                            conf10= (fatt[9].Z_Confermato__c );

                        if(fattSize>10)
                            conf11= (fatt[10].Z_Confermato__c );

                        if(fattSize>11)
                            conf12= (fatt[11].Z_Confermato__c );

                        /*this.loadRighe();
                        this.caricaConf();*/
                    }

                }
                else{isVisible = false;VariabiliStatiche.isFattPotSave = false;}
            }

        }
        return null;
    }

    public PageReference Save(){
        //28/01/2011:ABorsani:Verifico un'eventuale variazione della trattativa
        Trattativa__c newOpp=[SELECT Id, systemmodstamp FROM Trattativa__c WHERE Id= :trat.Id FOR Update];

        if(newOpp.SystemModstamp!= trat.SystemModstamp){isVisible = false; VariabiliStatiche.isFattPotSave = false;SystemMessage.messageError('La trattativa ha subito nel frattempo una variazione: si prega di ricaricare la pagina e riprovare.');}
        else {
            If (!bloccaFatturato()) {//BICSWITCHON
                //Richiamo il metodo dopo aver premuto "Calcola"
                if (!SalvaFatturati(true)) {
                    loadRighe();

                    //21/09/2010:ABorsani: rendo visibile il bottone "Salva"
                    isVisible = true;

                    mycalcoloTotMese();
                    if (!soglia1Superata) {//BICSWITCHON
                        if (trat.Fase__c == '05') {   //Chiusa
                            checkChiusuraFatturati(true);

                            MDN__c mdnCost = MDN__c.getInstance();
                            System.debug('trattta ' + trat);
                            /*if (insFattCompl &&
                                     (*//*!trat.MDN_CG_Propagata__c && BICSWITCHON non più in uso*//* hasFattPot && soglia1Superata && !isScostAppr) == false &&
                                    ((fattChanged && confChanged) || (fattChanged && !confChanged) || ((!fattChanged && confChanged) && (*//*trat.ScostamentoPotenziale__c > mdnCost.SogliaScostamento1__c && trat.ScostamentoPotenziale__c < mdnCost.SogliaScostamento2__c BICSWITCHON al posto di esso ho inserito il controllo su Percentuale_Scostamento__c *//* trat.ScostamentoPotenziale__c < trat.Percentuale_Scostamento__c && !trat.Z_Approv_scost1__c  *//*&& !trat.MDN_CG_Propagata__c BICSWITCHON non più in uso*//*))) == false && !(trat.ScostamentoPotenziale__c > trat.Percentuale_Scostamento__c*//*mdnCost.SogliaScostamento2__c BICSWITCHON al posto di esso ho inserito  Percentuale_Scostamento__c *//*)) {*/


                            if (insFattCompl &&
                                    ((fattChanged && confChanged) || (fattChanged && !confChanged)) == false && (trat.ScostamentoPotenziale__c <= trat.Percentuale_Scostamento__c)) {
                                trat.Fatturato_Completato__c = true;/*update trat; BICSWITCHON*/
                            }
                            update trat;/*BICSWITCHON*/
                            //Il blocco deve essere eseguito se ho fatt potenziale>0
                            //07/01/2011:ABorsani: il blocco NON deve essere eseguito per le trattative C&G propagate
                            /*if (!trat.MDN_CG_Propagata__c && hasFattPot && soglia1Superata && !isScostAppr) {
                                Map<Id, String> mapOptyErr = new Map<Id, String>();
                                GestioneScost1Tratt.Soglia1Superata(new Map<Id, Trattativa__c>{
                                        trat.Id => trat
                                }, mapOptyErr);

                                if(mapOptyErr.isEmpty()){ BICSWITCHON
                                    //La trattativa ritornerà in approvazione
                                    //mappaFase::{02=In Approvazione, 03=Negoziazione, 04=Non Approvata, 05=Approvata, 06=Revocata, 07=Chiusa, 08=Annullata}
                                    if(trat.Fase__c=='03'){//negoziazione

                                        VariabiliStatiche.isFattPotSave = true;
                                        update trat;

                                        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                                        req.setObjectId(trat.Id);
                                        Approval.process(req);
                                        VariabiliStatiche.isFattPotSave = false;
                                        List<Task> taskList = new List<Task>();
                                        List<Id> userList = new List<Id>{trat.OwnerId};
                                        if(trat.Approvatore_1__c!=null && trat.Approvatore_MKO1__c==null){userList.add(trat.Approvatore_1__c);}
                                        if(trat.Approvatore_1__c==null && trat.Approvatore_MKO1__c!=null){userList.add(trat.Approvatore_MKO1__c);}
                                        Date dtToday = Date.today();

                                        for(Id userId: userList){
                                            taskList.add(new Task(OwnerId = userId,whatId = trat.Id,ActivityDate = dtToday,Description = 'Il titolare della trattativa '+ trat.Name+' ha richiesto l\'approvazione della stessa per valori potenziali di fatturato che superano la soglia.',subject = 'Richiesta ulteriore approvazione trattativa '+ trat.Name+' per superamento soglia fatturato.'));
                                        }
                                        insert taskList;
                                    } //if(trat.Fase__c==Cost.STAGE_NAME_NEGOZIAZIONE)

                                } //if(mapOptyErr.isEmpty())//if(msg=='')
                                else{SystemMessage.messageError('Non è possibile mandare in approvazione la trattativa per il seguente errore: '+mapOptyErr.values()[0]+' . Contattare l\'amministratore del sistema.');return null;}

                            }*/ //if(hasFattPot && soglia1Superata && !isScostAppr)
                            return new PageReference('/' + trat.Id);
                        } //if(trat.Fase__c == Cost.STAGE_NAME_CHIUSA)
                        else {
                            SystemMessage.messageError('Non è possibile effettuare alcuna operazione perché la trattativa si trova nella fase ' + mappaFase.get(trat.Fase__c));return null;
                        }
                    } else {//BICSWITCHON
                        conf1 = false;
                        conf2 = false;
                        conf3 = false;
                        conf4 = false;
                        conf5 = false;
                        conf6 = false;
                        conf7 = false;
                        conf8 = false;
                        conf9 = false;
                        conf10 = false;
                        conf11 = false;
                        conf12 = false;
                    }

                } //if(!SalvaFatturati(true))
                else {
                    //E' stato rilevato un errore durante il salvataggio dei fatturati
                    isVisible = false;
                }
            }
        }
        return null;
    }

    boolean SalvaFatturati(boolean isSave){

        boolean error = false;
        List<Z_Fatturato_Periodo__c> fattToUpdate = new List<Z_Fatturato_Periodo__c>();
        boolean toUpdate = false;
        fattChanged = false;
        confChanged = false;

        for(Integer i=0; i<rf.get(0).periodi; i++){

            //Scorro le righe MDN
            for(RigheFatturato curr: rf){

                if(!fattChanged){
                    if(!curr.righeFattPer.get(i).Z_Confermato__c && curr.righeFattPer.get(i).Z_Fatt_Pot__c!=curr.getFattPeriodo(i)){fattChanged= true;}
                    else if(curr.righeFattPer.get(i).Z_Confermato__c && curr.righeFattPer.get(i).Z_Fatturato_Effettivo__c!=curr.getFattPeriodo(i)){fattChanged= true;}
                }
                if(!confChanged && !curr.righeFattPer.get(i).Z_Confermato__c && this.getConf(i)){ confChanged = true;}
            }
            if(fattChanged && confChanged){break;}

        }

       /* MDN__c mdnCost = MDN__c.getInstance();BICSWITCHON*/
        System.debug(' controlli ' + trat.Z_Approv_scost1__c + ' '+ userNoRM + ' '+trat.Percentuale_Scostamento__c+ ' '+ trat.ScostamentoPotenziale__c + ' ' + fattChanged + ' ' + confChanged);
        //if((fattChanged && confChanged) || (fattChanged&& !confChanged))
        if((fattChanged && confChanged) || (fattChanged&& !confChanged) ||
                //NON confermo il fatturato per impedire che sia messa la spunta su "inserimento fatturato completato":
                // si previene il fatto in cui l'approvazione della trattativa sia successiva la chiusura della stessa
                ((!fattChanged && confChanged) && (/*trat.ScostamentoPotenziale__c>mdnCost.SogliaScostamento1__c && trat.ScostamentoPotenziale__c<mdnCost.SogliaScostamento2__c BICSWITCHON al posto di esso ho inserito il controllo su Percentuale_Scostamento__c */trat.ScostamentoPotenziale__c<trat.Percentuale_Scostamento__c && !trat.Z_Approv_scost1__c /*&& !trat.MDN_CG_Propagata__c BICSWITCHON non più in uso*/))){

            System.debug('$$$$ scostamento minore percentuale');
            //Aggiorno solamente i fatturati SENZA CONFERMARE

            for(Integer i=0; i<rf.get(0).periodi; i++){
                //Scorro le righe MDN
                for(RigheFatturato curr: rf){

                    if(isSave && this.getConf(i)){
                        if(!curr.righeFattPer.get(i).Z_Confermato__c) {
                            curr.righeFattPer.get(i).Z_Confermato__c = true;
                            curr.righeFattPer.get(i).Z_Fatturato_Effettivo__c = curr.getFattPeriodo(i);
                            curr.righeFattPer.get(i).Z_Fatt_Pot__c = 0;
                            toUpdate = true;
                        } //if(!curr.righeFattPer.get(i).Z_Confermato__c)
                    } else {
                        if(!curr.righeFattPer.get(i).Z_Confermato__c && curr.righeFattPer.get(i).Z_Fatt_Pot__c!=curr.getFattPeriodo(i)){
                            curr.righeFattPer.get(i).Z_Fatt_Pot__c = curr.getFattPeriodo(i);
                            toUpdate = true;
                        }
                    }


                    if(toUpdate){
                        fattToUpdate.add(curr.righeFattPer.get(i));
                        toUpdate = false;
                    } //if(toUpdate)
                } //for(RigheFatturato curr: rf)
            } //for(Integer i=0; i<rf.get(0).periodi; i++)
        } //if((fattChanged && confChanged) || (fattChanged&& !confChanged))
        else if((!fattChanged && confChanged))// || (!fattChanged && !confChanged))
                {

                    //BICSWITCHON commentato l'if e sosttuito con quello sottostante
                    /*if((((trat.ScostamentoPotenziale__c>mdnCost.SogliaScostamento1__c && trat.ScostamentoPotenziale__c<mdnCost.SogliaScostamento2__c) || trat.ScostamentoPotenziale__c>=mdnCost.SogliaScostamento2__c) &&(trat.Z_Approv_scost1__c || trat.MDN_CG_Propagata__c || (!trat.Z_Approv_scost1__c && userNoRM))) || (trat.ScostamentoPotenziale__c<=mdnCost.SogliaScostamento1__c && !trat.Z_Approv_scost1__c) || (trat.ScostamentoPotenziale__c>=mdnCost.SogliaScostamento2__c && !trat.Z_Approv_scost1__c)){*/
                    if((trat.Z_Approv_scost1__c || (!trat.Z_Approv_scost1__c && userNoRM) ) || (trat.ScostamentoPotenziale__c>=trat.Percentuale_Scostamento__c && !trat.Z_Approv_scost1__c)){

                        for(Integer i=0; i<rf.get(0).periodi; i++)
                        {
                            //Scorro le righe MDN
                            for(RigheFatturato curr: rf)
                            {
                                //Verifico se il fatturato sia da confermare
                                if(this.getConf(i))
                                {
                                    if(isSave) //Ho premuto il bottone "Salva"
                                        //Dalla maschera ho confermato il fatturato e verifico se i fatturati delle
                                        //istanze di Z_Fatturato_Periodo__c sono già confermate
                                        if(!curr.righeFattPer.get(i).Z_Confermato__c)
                                        {
                                            curr.righeFattPer.get(i).Z_Confermato__c = true;
                                            curr.righeFattPer.get(i).Z_Fatturato_Effettivo__c = curr.getFattPeriodo(i);
                                            curr.righeFattPer.get(i).Z_Fatt_Pot__c = 0;
                                            toUpdate = true;
                                        } //if(!curr.righeFattPer.get(i).Z_Confermato__c)

                                    //Verifico se il fatturato sia da aggiornare
                                    if(toUpdate)
                                    {
                                        fattToUpdate.add(curr.righeFattPer.get(i));
                                        toUpdate = false;
                                    } //if(toUpdate)
                                } //if(this.getConf(i))
                            } //for(RigheFatturato curr: rf)
                        } //for(Integer i=0; i<rf.get(0).periodi; i++)
                    }
                } //if(!fattChanged && confChanged)

        try{
            trat = [SELECT Id, Name, Numero_Mesi__c,Fase__c,Tipo_Trattativa__c,//,Z_Stato_Approvazione__c
                    Soglia_Scost1_Superata__c, Fatturato_Target__c, /*TrattativaOneShot__c, BICSWITCHON , il flag non verrà più utilizzato*/ Fatturato_Completato__c,Z_Approv_scost1__c,
                    Periodo_Dal__c,OwnerId, Approvatore_1__c,Ruolo_Approv1__c,Approvatore_2__c,Ruolo_Approv2__c,
                    Approvatore_3__c,Ruolo_Approv3__c,Approvatore_4__c,Ruolo_Approv4__c,Approvatore_5__c,Ruolo_Approv5__c,
                    CoordinatoreOwner__c,Area_Competenza__c,/*MDN_CG_Propagata__c,BICSWITCHON non più in uso*/ Percentuale_Scostamento__c, systemmodstamp, UltimoPeriodoScostamento__c, Approvatore_MKO1__c, FatturatoPotenziale__c/*BICSWITCHON*/,Fatturato_effettivo__c/*BICSWITCHON*/
            FROM Trattativa__c WHERE Id= :trat.Id];

            if(trat.Fase__c=='05'){//Chiusa
                VariabiliStatiche.isFattPotSave = true;
                update fattToUpdate;
                VariabiliStatiche.isFattPotSave = false;


                this.checkChiusuraFatturati(isSave);
                if(insFattCompl)
                    SystemMessage.messageInfo('Inserimento del fatturato per questa trattativa completato.');
            }
        }
        catch(DMLException e){SystemMessage.messageError(e);this.loadRighe();this.caricaConf();this.rilevaPeriodoBlocco();error = true;}
        catch(Exception e){SystemMessage.controllerError('RigheMDN_Manager', e);this.loadRighe();this.caricaConf();this.rilevaPeriodoBlocco();error = true;}
        return error;
    }

    public PageReference cancel(){PageReference page = new PageReference('/'+trat.Id);page.setRedirect(true); return page;}

    public boolean mycalcoloTotMese(){
        //Ripulisco la griglia
        rf.clear();

        for(Z_Righe_MDN__c riga: righe){
            if(!riga.Righe_fatturato__r.isEmpty()){
                rf.add(new RigheFatturato(riga));
            }
        }

        //Riazzero i totali
        for(Integer i=0; i<12; i++){
            this.setTot(i,0,0);
        }

        //Ricalcolo i totali
        for(Integer i=0; i<12; i++){
            for(RigheFatturato curr: rf){
                this.setTot(i,this.getTotFatt(i)+curr.getFattPeriodo(i),this.getTotRec(i)+curr.getRecPeriodo(i));
            }
        }

        fatturatoTotale = tot1+tot2+tot3+tot4+tot5+tot6+tot7+tot8+tot9+tot10+tot11+tot12;
        recTot = rec1+rec2+rec3+rec4+rec5+rec6+rec7+rec8+rec9+rec10+rec11+rec12;

        //Verifico lo scostamento ricaricando la trattativa
        loadTrattativa();
        isScostAppr = trat.Z_Approv_scost1__c? true : false;
        hasFattPot = (trat.FatturatoPotenziale__c==null || trat.FatturatoPotenziale__c==0)? false : true;

        //11/01/2011:ABorsani: aggiunta istruzione
        userNoRM = CheckTratOwner(trat);

        showApprovazione = false;//BICSWITCHON

        //01/10/2010:ABorsani: rimuovo i messaggi presenti
        ApexPages.Message[] messages = ApexPages.getMessages();
        for(ApexPages.Message m: messages)
            m = null;
        if(!blockButton){//BICSWITCHON


            if(isScostAppr){SystemMessage.messageInfo('L\'approvatore della trattativa ha confermato il superamento della soglia di scostamento.');}

            MDN__c mdnCost = MDN__c.getInstance();
            /* BICSWITCHON if(trat.ScostamentoPotenziale__c>mdnCost.SogliaScostamento2__c){SystemMessage.messageError('Il fatturato totale genera un recupero potenziale troppo elevato quindi al salvataggio della conferma la trattativa sarà revocata.');soglia1Superata = false;}
            else*/
            System.debug('scostamenti ' + trat.ScostamentoPotenziale__c +' ' +trat.Percentuale_Scostamento__c );
            System.debug('scostamenti ' + isScostAppr +' ' +hasFattPot );
            if(trat.ScostamentoPotenziale__c.intValue()>trat.Percentuale_Scostamento__c){//BICSWITCHON sostituito mdnCost.SogliaScostamento1__c al posto di trat.Percentuale_Scostamento__c // 04/01/2021 aggiunto intValue
                if(!isScostAppr && hasFattPot){
                    //07/01/2011:ABorsani: definizione messaggio specifico per trattativa C&G propagata
                    //if(!trat.MDN_CG_Propagata__c){BICSWITCHON non più in uso
                        //28/04/2014:ABorsani:commentato in quanto la riapprovazione dovrà utilizzare gli stessi approvatori
                        if(!userNoRM || (userNoRM && (trat.Approvatore_1__c!=null || trat.Approvatore_MKO1__c!=null))){SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento  è necessario eseguire l\'Invio in Approvazione per proseguire') /*' quindi al salvataggio, la trattativa sarà riportata nella fase '+mappaFase.get('03')+'.')BICSWITCHON*/; showApprovazione = true;isVisible = false;/*BICSWITCHON*/}
                        else if((userNoRM && trat.Approvatore_1__c==null && trat.Approvatore_MKO1__c==null )){SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento ma la trattativa non ha approvatori  per cui non è possibile procedere con la richiesta di approvazione. Modificare i valori restando al di sotto della soglia consentita per proseguire'); isVisible = false; /*BICSWITCHON*//*al salvataggio la trattativa, avendo un titolare senza coordinatore né RM, rimarrà nella fase '+mappaFase.get('07')+'.'); BICSWITCHON*/}

                    //}
                    //BICSWITCHON
                    //else{SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento ma al salvataggio la trattativa, essendo derivata dalla propagazione "C&G", rimarrà nella fase '+mappaFase.get('07')+'.');}

                }
                else{
                    //La trattativa ha solamente dei fatturati confermati che superano lo scostamento 1
                    if(!isScostAppr && !hasFattPot){
                        //07/01/2011:ABorsani: definizione messaggio specifico per trattativa C&G propagata
                        //if(!trat.MDN_CG_Propagata__c){ BICSWITCHON non più in uso
                            //28/04/2014:ABorsani:commentato in quanto la riapprovazione dovrà utilizzare gli stessi approvatori
                            if(!userNoRM || (userNoRM && trat.Approvatore_1__c!=null || trat.Approvatore_MKO1__c!=null)){SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento  è necessario eseguire l\'Invio in Approvazione per proseguire'); showApprovazione = true;isVisible = false;/*BICSWITCHON*//*quindi, in presenza di importi diversi da zero NON confermati, al salvataggio la trattativa sarà riportata nella fase '+mappaFase.get('03')+'.'); BICSWITCHON*/}
                            else if((userNoRM && trat.Approvatore_1__c==null && trat.Approvatore_MKO1__c==null)){SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento ma la trattativa non ha approvatori  per cui non è possibile procedere con la richiesta di approvazione. Modificare i valori restando al di sotto della soglia consentita per proseguire'); isVisible = false; /*BICSWITCHON*//*quindi, in presenza di importi diversi da zero NON confermati, al salvataggio la trattativa, avendo un titolare senza coordinatore né RM, rimarrà nella fase '+mappaFase.get('07')+'.'); BICSWITCHON*/}
                        //}
                        //BICSWITCHON
                        //else{SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento quindi, in presenza di importi diversi da zero NON confermati, al salvataggio la trattativa, essendo derivata dalla propagazione "C&G", rimarrà nella fase '+mappaFase.get('07')+'.');}

                    }
                }
                soglia1Superata = true;
            }
            else{soglia1Superata = false; }
        }else{
            soglia1Superata = true;//BICSWITCHON
        }

        return soglia1Superata;
    }

    void checkChiusuraFatturati(Boolean up){
        Integer ultimoPeriodo = righe.get(0).Righe_fatturato__r.size()-1;
        if(this.getConf(ultimoPeriodo)){
            if(trat.Numero_Mesi__c == ultimoPeriodo +1){insFattCompl = true;}
            else{insFattCompl = false;}
        }
        else{insFattCompl = false;}
    }

    /*
    * A seconda del numero di periodi di validità della trattativa e del mese corrente,
    * vengono popolate le variabili contenenti un Stringa che mostri mese-anno del periodo.
    */
    public void caricaPeriodi(Boolean all){

        blocConferma1 = true;//BICSWITCHON
        blocConferma2 = true;//BICSWITCHON
        blocConferma3 = true;//BICSWITCHON
        blocConferma4 = true;//BICSWITCHON
        blocConferma5 = true;//BICSWITCHON
        blocConferma6 = true;//BICSWITCHON
        blocConferma7 = true;//BICSWITCHON
        blocConferma8 = true;//BICSWITCHON
        blocConferma9 = true;//BICSWITCHON
        blocConferma10 = true;//BICSWITCHON
        blocConferma11 = true;//BICSWITCHON
        blocConferma12 = true;//BICSWITCHON

        //04/01/2011:ABorsani:gestione visualizzazione fatturato mesi anno precedente
        Integer currYearMonth=  UnisciAnnoMese(Date.today());

        List<Z_Fatturato_Periodo__c> fatt =  righe.get(0).Righe_fatturato__r;

        integer fattSize = fatt.size();

        if(fattSize>0 /*&& (currYearMonth> UnisciAnnoMese(fatt[0].Z_Dal__c) || all) BICSWITCHON*/){
            periodo1 = fatt[0].Z_Dal__c.month() + '-' + fatt[0].Z_Dal__c.year();
            blocConferma1 = currYearMonth> UnisciAnnoMese(fatt[0].Z_Dal__c) ? false : true;//BICSWITCHON
        }

        if(fattSize>1 /*&& (currYearMonth> UnisciAnnoMese(fatt[1].Z_Dal__c) || all) BICSWITCHON*/){
            periodo2 = fatt[1].Z_Dal__c.month() + '-' + fatt[1].Z_Dal__c.year();
            blocConferma2 = currYearMonth> UnisciAnnoMese(fatt[1].Z_Dal__c) ? false : true;//BICSWITCHON
        }

        if(fattSize>2 /*&& (currYearMonth> UnisciAnnoMese(fatt[2].Z_Dal__c) || all) BICSWITCHON*/){
            periodo3 = fatt[2].Z_Dal__c.month() + '-' + fatt[2].Z_Dal__c.year();
            blocConferma3 = currYearMonth> UnisciAnnoMese(fatt[2].Z_Dal__c) ? false : true;//BICSWITCHON
        }

        if(fattSize>3 /*&& (currYearMonth> UnisciAnnoMese(fatt[3].Z_Dal__c) || all) BICSWITCHON*/) {
            periodo4 = fatt[3].Z_Dal__c.month() + '-' + fatt[3].Z_Dal__c.year();
            blocConferma4 = currYearMonth> UnisciAnnoMese(fatt[3].Z_Dal__c) ? false : true;//BICSWITCHON
        }

        if(fattSize>4 /*&& (currYearMonth> UnisciAnnoMese(fatt[4].Z_Dal__c) || all) BICSWITCHON*/) {
            periodo5 = fatt[4].Z_Dal__c.month() + '-' + fatt[4].Z_Dal__c.year();
            blocConferma5 = currYearMonth> UnisciAnnoMese(fatt[4].Z_Dal__c) ? false : true;//BICSWITCHON
        }

        if(fattSize>5 /*&& (currYearMonth> UnisciAnnoMese(fatt[5].Z_Dal__c) || all) BICSWITCHON*/){
            periodo6 = fatt[5].Z_Dal__c.month() + '-' + fatt[5].Z_Dal__c.year();
            blocConferma6 = currYearMonth> UnisciAnnoMese(fatt[5].Z_Dal__c) ? false : true;//BICSWITCHON
        }
        if(fattSize>6 /*&& (currYearMonth> UnisciAnnoMese(fatt[6].Z_Dal__c) || all) BICSWITCHON*/){
            periodo7 = fatt[6].Z_Dal__c.month() + '-' + fatt[6].Z_Dal__c.year();
            blocConferma7 = currYearMonth> UnisciAnnoMese(fatt[6].Z_Dal__c) ? false : true;//BICSWITCHON
        }
        if(fattSize>7 /*&& (currYearMonth> UnisciAnnoMese(fatt[7].Z_Dal__c) || all) BICSWITCHON*/){
            periodo8 = fatt[7].Z_Dal__c.month() + '-' + fatt[7].Z_Dal__c.year();
            blocConferma8 = currYearMonth> UnisciAnnoMese(fatt[7].Z_Dal__c) ? false : true;//BICSWITCHON
        }
        if(fattSize>8 /*&& (currYearMonth> UnisciAnnoMese(fatt[8].Z_Dal__c) || all) BICSWITCHON*/){
            periodo9 = fatt[8].Z_Dal__c.month() + '-' + fatt[8].Z_Dal__c.year();
            blocConferma9 = currYearMonth> UnisciAnnoMese(fatt[8].Z_Dal__c) ? false : true;//BICSWITCHON
        }
        if(fattSize>9 /*&& (currYearMonth> UnisciAnnoMese(fatt[9].Z_Dal__c) || all) BICSWITCHON*/){
            periodo10 = fatt[9].Z_Dal__c.month() + '-' + fatt[9].Z_Dal__c.year();
            blocConferma10 = currYearMonth> UnisciAnnoMese(fatt[9].Z_Dal__c) ? false : true;//BICSWITCHON
        }
        if(fattSize>10 /*&& (currYearMonth> UnisciAnnoMese(fatt[10].Z_Dal__c) || all) BICSWITCHON*/){
            periodo11 = fatt[10].Z_Dal__c.month() + '-' + fatt[10].Z_Dal__c.year();
            blocConferma11 = currYearMonth> UnisciAnnoMese(fatt[10].Z_Dal__c) ? false : true;//BICSWITCHON
        }
        if(fattSize>11 /*&& (currYearMonth> UnisciAnnoMese(fatt[11].Z_Dal__c) || all) BICSWITCHON*/){
            periodo12 = fatt[11].Z_Dal__c.month() + '-' + fatt[11].Z_Dal__c.year();
            blocConferma12 = currYearMonth> UnisciAnnoMese(fatt[11].Z_Dal__c) ? false : true;//BICSWITCHON
        }
    }

    //04/01/2011:ABorsani: creato metodo che restituisce la concatenazione di
    //anno e mese convertito in numero
    integer UnisciAnnoMese(Date dtValue){

        String sValue;

        if(dtValue.month()<10)
            sValue= dtValue.year()+'0'+dtValue.month();
        else
                sValue= ''+dtValue.year()+dtValue.month();

        return Integer.valueOf(sValue);
    }

    //Valorizza le variabili che indicano la conferma o meno del fatturato su ogni periodo
    public void caricaConf(){

        List<Z_Fatturato_Periodo__c> fatt =  righe.get(0).Righe_fatturato__r;
        integer fattSize = fatt.size();

        if(fattSize>0)
            conf1= (fatt[0].Z_Confermato__c || conf1);

        if(fattSize>1)
            conf2= (fatt[1].Z_Confermato__c || conf2);

        if(fattSize>2)
            conf3= (fatt[2].Z_Confermato__c || conf3);

        if(fattSize>3)
            conf4= (fatt[3].Z_Confermato__c || conf4);

        if(fattSize>4)
            conf5= (fatt[4].Z_Confermato__c || conf5);

        if(fattSize>5)
            conf6= (fatt[5].Z_Confermato__c || conf6);

        if(fattSize>6)
            conf7= (fatt[6].Z_Confermato__c || conf7);

        if(fattSize>7)
            conf8= (fatt[7].Z_Confermato__c || conf8);

        if(fattSize>8)
            conf9= (fatt[8].Z_Confermato__c || conf9);

        if(fattSize>9)
            conf10= (fatt[9].Z_Confermato__c || conf10);

        if(fattSize>10)
            conf11= (fatt[10].Z_Confermato__c || conf11);

        if(fattSize>11)
            conf12= (fatt[11].Z_Confermato__c || conf12);

    }

    //Recupera il valore attuale della conferma del periodo indicato nel parametro
    public Boolean getConf(Integer periodo){

        if(periodo==0)
            return conf1;
        else if(periodo==1)
            return conf2;
        else if(periodo==2)
            return conf3;
        else if(periodo==3)
            return conf4;
        else if(periodo==4)
            return conf5;
        else if(periodo==5)
            return conf6;
        else if(periodo==6)
            return conf7;
        else if(periodo==7)
            return conf8;
        else if(periodo==8)
            return conf9;
        else if(periodo==9)
            return conf10;
        else if(periodo==10)
            return conf11;
        else if(periodo==11)
            return conf12;
        else{return null;}

    }

    //Restituisce il totale del fatturato per il periodo specificato
    public Decimal getTotFatt(Integer periodo){

        if(periodo==0)
            return tot1;
        else if(periodo==1)
            return tot2;
        else if(periodo==2)
            return tot3;
        else if(periodo==3)
            return tot4;
        else if(periodo==4)
            return tot5;
        else if(periodo==5)
            return tot6;
        else if(periodo==6)
            return tot7;
        else if(periodo==7)
            return tot8;
        else if(periodo==8)
            return tot9;
        else if(periodo==9)
            return tot10;
        else if(periodo==10)
            return tot11;
        else if(periodo==11)
            return tot12;
        else{return null;}
    }

    //Restituisce il totale del recupero per il periodo specificato
    public Decimal getTotRec(Integer periodo){

        if(periodo==0)
            return rec1;
        else if(periodo==1)
            return rec2;
        else if(periodo==2)
            return rec3;
        else if(periodo==3)
            return rec4;
        else if(periodo==4)
            return rec5;
        else if(periodo==5)
            return rec6;
        else if(periodo==6)
            return rec7;
        else if(periodo==7)
            return rec8;
        else if(periodo==8)
            return rec9;
        else if(periodo==9)
            return rec10;
        else if(periodo==10)
            return rec11;
        else if(periodo==11)
            return rec12;
        else
                return null;
    }

    //Imposta il totale del fatturato per il periodo specificato
    public void setTot(Integer periodo, Decimal valFatt, Decimal valRec){

        System.debug('setTot ' + periodo + ' '+ valFatt);
        if(periodo==0)
        {
            tot1 = valFatt;
            rec1 = valRec;
        }
        else if(periodo==1)
        {
            tot2 = valFatt;
            rec2 = valRec;
        }
        else if(periodo==2)
        {
            tot3 = valFatt;
            rec3 = valRec;
        }
        else if(periodo==3)
        {
            tot4 = valFatt;
            rec4 = valRec;
        }
        else if(periodo==4)
        {
            tot5 = valFatt;
            rec5 = valRec;
        }
        else if(periodo==5)
        {
            tot6 = valFatt;
            rec6 = valRec;
        }
        else if(periodo==6)
        {
            tot7 = valFatt;
            rec7 = valRec;
        }
        else if(periodo==7)
        {
            tot8 = valFatt;
            rec8 = valRec;
        }
        else if(periodo==8)
        {
            tot9 = valFatt;
            rec9 = valRec;
        }
        else if(periodo==9)
        {
            tot10 = valFatt;
            rec10 = valRec;
        }
        else if(periodo==10)
        {
            tot11 = valFatt;
            rec11 = valRec;
        }
        else if(periodo==11)
        {
            tot12 = valFatt;
            rec12 = valRec;
        }
    }

    //261012 RPEPE: metodo che controlla se il profilo è abilitato a creaere o erogare trattative,
    // se non è presente alcun record all'interno dell'oggetto Abilitazioni allora disabilito tutti i check
    //per le conferme dei fatturati!
    public void controllaAbilitazioneProfiliPerConferma(){

        //String idTrattativa = ApexPages.currentPage().getParameters().get(paramIdTratt);
        //String idTrattativa = stdCtrl.getId();
        //idTratt = ApexPages.currentPage().getParameters().get(paramIdTratt);
        Trattativa__c opp = [SELECT Id, Name, Tipo_Trattativa__c,Modalita_Recupero__c FROM Trattativa__c WHERE Id=:idTratt];

        if(opp!=null && opp.Modalita_Recupero__c=='MR02'){
            //  SZOCCHI DISABLED FOR TEST --> TO ANALYZE
            String message = ControlloAbilitazioneProfili.checkProfile(idTratt);
            if(message!=null && message!=''){
                disabilitaConf = true;
                if(!message.contains('Non sei abilitato a Erogare trattative!')){SystemMessage.messageWarning(message);}
            }
            else{disabilitaConf = false;}
        }
        else{disabilitaConf = false;}
    }

    //10/06/2010:ABorsani: creato metodo richiamato dal controllo apex:actionFunction
    public void CheckAndShowFatturati(){
        showQuickSave = false;
        conf1 = false;
        conf2 = false;
        conf3 = false;
        conf4 = false;
        conf5 = false;
        conf6 = false;
        conf7 = false;
        conf8 = false;
        conf9 = false;
        conf10 = false;
        conf11 = false;
        conf12 = false;

        if(idTratt!=null){
            //11/01/2011: ABorsani: aggiunto campi OwnerId,Owner.Z_Coordinatore__c,Owner.Z_Region_Utente__c
            //29/04/2014: ABorsani: aggiunto campo Approvatore_1__c, Approvatore_MKO1__c
            //26/06/2018: ABorsani: sostituzione campo Owner.Z_Region_Utente__c con Owner.Z_Area__c
            trat = [SELECT Id, Name, Numero_Mesi__c,Fase__c,Tipo_Trattativa__c,Soglia_Scost1_Superata__c, Fatturato_Target__c, /*TrattativaOneShot__c, BICSWITCHON , il flag non verrà più utilizzato*/ Fatturato_Completato__c,Periodo_Dal__c, Z_Approv_scost1__c,FatturatoPotenziale__c,UltimoPeriodoScostamento__c, /*MDN_CG_Propagata__c,BICSWITCHON non più in uso*/ OwnerId, CoordinatoreOwner__c,Area_Competenza__c,systemmodstamp, Approvatore_1__c, Approvatore_MKO1__c,Fatturato_effettivo__c/*BICSWITCHON*/, Percentuale_Scostamento__c FROM Trattativa__c WHERE id=:idTratt];

            //29/09/2010:ABorsani: aggiunte variabili
            isTrattCG = trat.Tipo_Trattativa__c == Cost.NEGOZIAZIONE_01? true : false;
            isScostAppr = trat.Z_Approv_scost1__c? true : false;
            hasFattPot = (trat.FatturatoPotenziale__c==null || trat.FatturatoPotenziale__c==0)? false : true;
            /*
			BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01
			isOneShot = trat.TrattativaOneShot__c;
			*/

            isOneShot = trat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01;

            //11/01/2011: ABorsani: aggiunta istruzione
            userNoRM = CheckTratOwner(trat);

            /*
              BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01
               if(!trat.TrattativaOneShot__c)
              */
            if(trat.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_01){
                //Carico le righe MDN assieme ai fatturati
                this.loadRighe();
                rf = new List<RigheFatturato>();
                //if(righe.size()>0)
                if(!righe.isEmpty())
                {
                    //03/03/2011:ABorsani: cancello il messaggio sull'inesistenza di fatturati
                    for(ApexPages.Message m: ApexPages.getMessages())
                        m = null;

                    //10/06/2010:ABorsani: creo lista di fatturati che sono eventualmente da inserire
                    List<Z_Fatturato_Periodo__c> listFatt=new List<Z_Fatturato_Periodo__c>();

                    if(trat.Fase__c=='05' && (trat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_02 || trat.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_05)){
                        //Procedo con l'eventuale generazione di fatturati nulli
                        for(Z_Righe_MDN__c riga: righe){if(riga.Righe_fatturato__r.isEmpty()){CreaFatturatiNulli(listFatt,trat,riga);}}
                        if(!listFatt.isEmpty()){Database.insert(listFatt, true);this.loadRighe();} //if(listFatt.size()>0)
                    } //if(trat.Fase__c==Cost.STAGE_NAME_CHIUSA &&

                    mycalcoloTotMese();
                    this.caricaPeriodi(false);
                    this.caricaConf();
                    this.rilevaPeriodoBlocco();

                    if(trat.Fatturato_Completato__c){SystemMessage.messageInfo('Inserimento del fatturato per questa trattativa completato.');}

                } //if(!righe.isEmpty()))
                else{SystemMessage.messageError('Nessuna riga trattativa inserita.');}


            } //if(!trat.TrattativaOneShot__c )
            else{SystemMessage.messageError('Non è possibile gestire il fatturato di trattative One-Shot.');}


        }
    }

    //11/01/2011:ABorsani: verifica l'esistenza degli approvatori nel caso sia superata
    //la soglia di scostamento 1
    boolean CheckTratOwner(Trattativa__c trat){

        //11/01/2011: Verifico il titolare della trattativa
        if(trat.CoordinatoreOwner__c==null)
        {   //Nessun coordinatore specificato: verifico che esista il RM

            //Recupero il RM della region dell'utente titolare della trattativa
            //26/06/2018: ABorsani: sostituzione campo Owner.Z_Region_Utente__c con Owner.Z_Area__c
            List<User> userRM=[select id from User where UserRole.Name like :(Cost.RVM_STARTS_WITH + trat.Area_Competenza__c) and isActive=true];
            if(!userRM.isEmpty()){return false;}
            else{return true;}

        } //if(trat.Owner.Z_Coordinatore__c==null)
        else{return false;}

    }

    void CreaFatturatiNulli(List<Z_Fatturato_Periodo__c> listFatt, Trattativa__c trat,Z_Righe_MDN__c riga){

        Date month= null;

        Integer mese = trat.Periodo_Dal__c.month();
        for(Integer i=0; i<trat.Numero_Mesi__c; i++){

            Z_Fatturato_Periodo__c fat = new Z_Fatturato_Periodo__c();
            fat.Z_Righe_MDN__c = riga.Id;
            fat.Z_Fatturato_Effettivo__c = 0;
            //12/10/2010:ABorsani: aggiunta istruzione
            fat.Z_Fatt_Pot__c = 0;
            fat.Z_Confermato__c = false;
            fat.Z_Dal__c = date.newInstance(trat.Periodo_Dal__c.year(), mese, 1);
            fat.Z_Al__c = date.newInstance(trat.Periodo_Dal__c.year(), mese, Date.daysInMonth(trat.Periodo_Dal__c.year(), mese));
            listFatt.add(fat);
            mese++;
        }
    }

    void rilevaPeriodoBlocco(){
        periodBlock = 0;periodBlock = (trat.UltimoPeriodoScostamento__c == null? 0 : trat.UltimoPeriodoScostamento__c);
    }

    //BICSWITCHON
    public Boolean bloccaFatturato(){

        //Riazzero i totali
        for(Integer i=0; i<12; i++){
            this.setTot(i,0,0);
        }

        //Ricalcolo i totali
        for(Integer i=0; i<12; i++){
            for(RigheFatturato curr: rf){
                this.setTot(i,this.getTotFatt(i)+curr.getFattPeriodo(i),this.getTotRec(i)+curr.getRecPeriodo(i));
            }
        }

        fatturatoTotale = tot1+tot2+tot3+tot4+tot5+tot6+tot7+tot8+tot9+tot10+tot11+tot12;
        recTot = rec1+rec2+rec3+rec4+rec5+rec6+rec7+rec8+rec9+rec10+rec11+rec12;

        List<Z_Abilitazioni_MDN__c> listAbilitazioniMDN = [SELECT Id, Blocco_fatturato__c FROM Z_Abilitazioni_MDN__c WHERE Z_Region__c =:trat.Area_Competenza__c AND Z_ModalitaRecupero__c=:trat.Modalita_Recupero__c AND Z_MDN__c =:trat.Tipo_Trattativa__c];
        if( listAbilitazioniMDN!=null && listAbilitazioniMDN.size()>0){
            Boolean blocFatturato = listAbilitazioniMDN.get(0).Blocco_fatturato__c;
            Decimal valoreFatturato = (trat.FatturatoPotenziale__c!=null?trat.FatturatoPotenziale__c:0)+(trat.Fatturato_effettivo__c!=null?trat.Fatturato_effettivo__c:0);/*BICSWITCHON*/
            if(blocFatturato==true && fatturatoTotale>valoreFatturato){
                SystemMessage.messageError(' Non è possibile aumentare il totale fatturato');
                return true;
            }
        }
        return false;
    }
    //BICSWITCHON
    public void approva(){

        //28/01/2011:ABorsani:Verifico un'eventuale variazione della trattativa
        Trattativa__c newOpp=[SELECT Id,Name,Tipo_Trattativa__c,Fase__c,Approvazione_scostamento__c,
                Approvatore_MKO1__c,Approvatore_MKO2__c,Approvatore_MKO3__c,Approvatore_MKO4__c,Approvatore_MKO5__c,Approvatore_MKO6__c,Approvatore_MKO7__c,Approvatore_MKO8__c,
                Ruolo_Approv1__c,Ruolo_Approv2__c,Ruolo_Approv3__c,Ruolo_Approv4__c,Ruolo_Approv5__c,
                Approvatore_1__c,Approvatore_2__c,Approvatore_3__c,Approvatore_4__c,Approvatore_5__c,OwnerId, RecuperoPotenziale__c,Area_Competenza__c,CoordinatoreOwner__c, Percentuale_Scostamento__c
        FROM Trattativa__c
        WHERE Id= :trat.Id FOR Update];
        If((newOpp.Tipo_Trattativa__c == '05' || newOpp.Tipo_Trattativa__c == '02') && newOpp.Fase__c == '05'){
            newOpp.Approvazione_scostamento__c = 'In corso';

            Decimal valore = newOpp.RecuperoPotenziale__c;
            if(valore!=null && valore>0){
                valore = valore.setScale(4);
            }
            List<Z_Soglia_Approvazione__c> soglieSuperate = BS_RichiediApprovazioneController.getSoglieApprov(newOpp, valore);
            Map<String,String> 	mapApprovers = new Map<String,String>();
            BS_RichiediApprovazioneController.resetApprovatori(newOpp);
            BS_RichiediApprovazioneController.checkHierchicalApprovers(newOpp, soglieSuperate, mapApprovers);
            BS_RichiediApprovazioneController.checkMKO(newOpp, mapApprovers);

            update newOpp;

            userNoRM = CheckTratOwner(trat);
            if(userNoRM && trat.Approvatore_1__c==null && trat.Approvatore_MKO1__c==null){
                SystemMessage.messageWarning('Il fatturato totale ha superato la soglia di scostamento ma la trattativa non ha approvatori  per cui non è possibile procedere con la richiesta di approvazione. Modificare i valori restando al di sotto della soglia consentita per proseguire');
            }
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(newOpp.Id);
            if(!Test.isRunningTest()) {
                Approval.process(req);
                SystemMessage.messageConfirm('Trattativa inviata in approvazione');

            }

        }
    }

    public PageReference  bloccaInviaInAprovazione() {
        ApexPages.Message[] messages = ApexPages.getMessages();
        for (ApexPages.Message m : messages){
            m = null;
        }
        showApprovazione = false;
        return null;
    }
}