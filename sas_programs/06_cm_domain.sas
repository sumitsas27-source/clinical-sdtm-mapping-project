/*======================================================================
  PROGRAM: 06_CM_DOMAIN.SAS
  Purpose: Create SDTM Concomitant Medications (CM) domain
  Variables: STUDYID, USUBJID, CMSEQ, CMDECOD, CMTRT, CMDOSE, CMDOSU, CMFREQ, CMSTDTC, CMENDTC, CMROUTE
  Author: Clinical Programming Team
  Date: 2026-02-07
======================================================================*/

%macro create_cm_domain;

  %put NOTE: Creating Concomitant Medications (CM) domain;

  data sdtm.cm;
    set work.raw_cm;
    
    length STUDYID $12 USUBJID $20 CMSEQ 8 CMDECOD $100 CMTRT $100 
           CMDOSE $20 CMDOSU $20 CMFREQ $50 CMSTDTC $19 CMENDTC $19 CMROUTE $50;
    
    /* STUDYID */
    STUDYID = "STUDY001";
    
    /* USUBJID */
    USUBJID = trim(STUDYID) || "-" || trim(patient_id);
    
    /* CMSEQ - Concomitant Medication Sequence Number */
    CMSEQ = med_sequence;
    
    /* CMDECOD - Medication Dictionary Coded Term */
    CMDECOD = med_coded_term;
    
    /* CMTRT - Concomitant Medication */
    CMTRT = med_name;
    
    /* CMDOSE - Dose */
    CMDOSE = dose_value;
    
    /* CMDOSU - Dose Units */
    CMDOSU = dose_unit;
    
    /* CMFREQ - Frequency of Treatment */
    select (upcase(frequency));
      when("ONCE_DAILY") CMFREQ = "QD";
      when("TWICE_DAILY") CMFREQ = "BID";
      when("THREE_TIMES_DAILY") CMFREQ = "TID";
      when("FOUR_TIMES_DAILY") CMFREQ = "QID";
      when("WEEKLY") CMFREQ = "QW";
      when("MONTHLY") CMFREQ = "QM";
      when("AS_NEEDED") CMFREQ = "PRN";
      otherwise CMFREQ = frequency;
    end;
    
    /* CMSTDTC - Start Date/Time of Medication */
    if med_start_date ne . then
      CMSTDTC = put(med_start_date, datetime20.);
    else
      CMSTDTC = "";
    
    /* CMENDTC - End Date/Time of Medication */
    if med_end_date ne . then
      CMENDTC = put(med_end_date, datetime20.);
    else
      CMENDTC = "";
    
    /* CMROUTE - Route of Administration */
    select (upcase(route));
      when("ORAL") CMROUTE = "PO";
      when("INTRAVENOUS") CMROUTE = "IV";
      when("INTRAMUSCULAR") CMROUTE = "IM";
      when("SUBCUTANEOUS") CMROUTE = "SC";
      when("TOPICAL") CMROUTE = "TOPICAL";
      when("INHALATION") CMROUTE = "INHALATION";
      otherwise CMROUTE = route;
    end;
    
    keep STUDYID USUBJID CMSEQ CMDECOD CMTRT CMDOSE CMDOSU CMFREQ CMSTDTC CMENDTC CMROUTE;
    
  run;

  proc sort data=sdtm.cm;
    by USUBJID CMSEQ;
  run;

  %put NOTE: Concomitant Medications (CM) domain created successfully;
  
  /* Display summary */
  proc sql;
    select count(*) as record_count from sdtm.cm;
    quit;

%mend create_cm_domain;

%create_cm_domain;