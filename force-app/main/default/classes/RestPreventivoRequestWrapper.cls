public class RestPreventivoRequestWrapper {
    //public RestPreventivoRequestWrapper(){

    //}
    public String opportunityId {get;set;}
    public String ownerId{get;set;}
    public String tipo{get;set;}
    public String preventivoId{get;set;}
    //public String codicePreventivo{get;set;}
    public String ticketNumber{get;set;}
    public String sistemaOrigine{get;set;}
    public String nomePreventivo{get;set;}
    //MMARINELLI
    public Boolean creaNegoziazione{get;set;}
    public String stato{get;set;}
    public String noteFTC{get;set;}
    public String noteCliente{get;set;}
    public String preventivistaEsterno{get;set;}
    public String azione{get;set;} //20190723:LATRAP (valori ammessi: M - modifica / vuoto: sovrascrive)
    public String creazioneInCorso{get;set;} //20190723:LATRAP nuovo campo (valori ammessi: true - false)
    public String preventivistaQdr{get;set;} //20190723:LATRAP  nuovo campo


    public List<GruppoOfferta> gruppiOfferta{get;set;}

    public class GruppoOfferta{
        public String nomeGruppoOfferta{get;set;}
        public String descrizione{get;set;}
        public Decimal quantitaQuadri{get;set;}
        public String fornitore{get;set;}
        public String note{get;set;}
        public Decimal ricaricaQDR{get;set;}
        public Decimal oreMDOExtra{get;set;}
        public Decimal valoreACQExtra{get;set;}
        public Decimal costoTrasportoUnit{get;set;}
        public Decimal costoMatConsumoUnit{get;set;}
        public Boolean qdr{get;set;}
        public Boolean qmc{get;set;}
        public String azioneGruppo{get;set;} //20190723:LATRAP (valori ammessi: S - verifica nome e sovrascrive gruppo e righe, A - aggiunge gruppo + righe, AR - aggiunge righe)

        public List<RigaPreventivo> righePreventivo{get;set;}

    }

    public class RigaPreventivo{
        public Decimal posizione{get;set;}
        public String prodotto{get;set;}
        public Decimal quantita{get;set;}
        public Decimal costoPRI{get;set;}
        public Decimal margineMedioGG{get;set;}
        public Decimal sconto{get;set;}
        public Decimal scontoBase{get;set;} // BICSWT-828 20200928 sconto base da tipre
        public Decimal dimensioneA{get;set;}
        public Decimal dimensioneB{get;set;}
        public Decimal dimensioneC{get;set;}
        public Decimal dimensioneU{get;set;}
        public String numeroFinestre{get;set;}
        public String noteFinestre{get;set;}

        public Decimal variantePercentuale{get;set;}
        public Boolean prezzoNetto{get;set;}

        //MMARINELLI
        public Decimal prezzo{get;set;}
        public Boolean prezzoMinimo{get;set;}
    }

}