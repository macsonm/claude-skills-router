#!/usr/bin/env bash
# 2.classify.sh — для нераспределённых скилов предлагает проект по ключевым словам.
# Подсказка: проверьте вывод и впишите имена в нужные script-rules/keep/*.txt.
#
#   bash 2.classify.sh [файл]   (по умолчанию <BASE>/output/unassigned.txt)
# Вывод: ПРОЕКТ <TAB> имя-скила ; '?' = решить вручную.

set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BASE="${SKILLS_BASE:-$HERE}"
IN="${1:-$BASE/output/unassigned.txt}"
[ -f "$IN" ] || { echo "Нет $IN — сначала bash 1.discover.sh" >&2; exit 1; }

route() {
  s="$1"
  case "$s" in
    # --- Docker ---
    *docker*|*container-image*|*container-registry*|*container-escape*|*container-drift*|*container-security-scanning*|*distroless*|*grype*|*harbor*|*image-provenance*|*cosign*) echo "Docker	$s" ;;
    # --- Kubernetes ---
    *kubernetes*|*kube-bench*|*kubesec*|*pod-security*|*opa-gatekeeper*|*tetragon*|*calico*|*helm*|*etcd-security*|*rbac-hardening-for-kubernetes*) echo "Kubernetes	$s" ;;
    # --- CI-CD / supply chain / IaC ---
    *ci-cd*|*cicd*|*-pipeline*|*github-actions*|*gitlab-ci*|*-sast*|sast-*|*-dast*|*sbom*|*supply-chain*|*sca-dependency*|*secret-scanning*|*secrets-scanning*|*sigstore*|*in-toto*|*code-scanning*|*semgrep*|*code-signing*|*gitleaks*|*policy-as-code*|*infrastructure-as-code*|*devsecops*|*fuzz-testing-in-cicd*) echo "CI-CD	$s" ;;
    # --- Cloud (AWS/Azure/GCP) ---
    *-aws-*|aws-*|*-azure*|azure-*|*-gcp-*|gcp-*|*cloud-*|*-cloud*|*s3-*|*terraform*|*serverless*|*lambda*|*scout-suite*|*pacu*|*cartography*|*guardduty*|*cloudtrail*|*-iam-*|*sentinel*|*macie*|*nitro-enclave*|*envelope-encryption*|*cspm*|*kms*|*forseti*|*gcpbucketbrute*|*cryptomining-in-cloud*|*shadow-it-cloud*) echo "Cloud	$s" ;;
    # --- OT / ICS ---
    *scada*|*modbus*|*dnp3*|*-plc*|*plc-*|*historian*|*-ics-*|*ics-*|*-ot-*|*ot-*|*iec-62443*|*purdue*|*industrial-control*|*power-grid*|*oil-gas*|*s7comm*|*stuxnet*|*nozomi*|*dragos*|*claroty*) echo "OT-ICS	$s" ;;
    # --- Mobile ---
    *android*|*-ios-*|*ios-app*|*-mobile*|*mobile-*|*frida*|*mobsf*|*apktool*|*jadx*|*objection*|*deeplink*|*certificate-pinning*|*-intents*|*cellebrite*) echo "Mobile	$s" ;;
    # --- Ransomware ---
    *ransomware*) echo "Ransomware	$s" ;;
    # --- Phishing / Email ---
    *phishing*|*spearphishing*|*business-email-compromise*|*dmarc*|*dkim*|*-spf-*|*email-security*|*email-gateway*|*email-header*|*email-account-compromise*|*email-forwarding*|*email-sandboxing*|*proofpoint*|*mimecast*|*gophish*|*vishing*|*evilginx*|*brand-monitoring*|*impersonation*|*deepfake-audio*) echo "Phishing	$s" ;;
    # --- Cryptography ---
    *encryption*|*cryptograph*|*-tls-*|tls-*|*-ssl-*|ssl-*|*certificate-authority*|*openssl*|*ed25519*|*rsa-key*|*aes-*|*hsm*|*key-storage*|*key-pair*|*post-quantum*|*zero-knowledge-proof*|*digital-signature*|*end-to-end-encryption*|*certificate-lifecycle*|*certificate-transparency*|*disk-encryption*|*bitlocker*|*log-integrity-with-blockchain*) echo "Cryptography	$s" ;;
    # --- WebAppSec (доп. web/api тесты сверх Pentest) ---
    *graphql*|*-xss*|*sql-injection*|*ssrf*|*xxe*|*idor*|*broken-object*|*broken-function*|*broken-access*|*open-redirect*|*host-header*|*header-injection*|*xml-injection*|*business-logic*|*clickjacking*|*csrf*|*directory-traversal*|*web-cache*|*content-security-policy*|*http-parameter-pollution*|*deserialization*|*json-web-token*|*jwt-*|*-jwt*|*websocket*|*sensitive-data-exposure*|*soap-web-service*|*forced-browsing*|*mass-assignment*|*runtime-application-self-protection*|*smart-contract*|*-api-*|api-*|*template-injection*|*nosql-injection*|*type-juggling*|*prototype-pollution*|*request-smuggling*|*race-condition*|*broken-link-hijacking*|*excessive-data-exposure*|*modsecurity*|*web-application-scanning*|*web-application-vulnerability*|*42crunch*|*apigee*|*restler*|*nikto*|*heap-spray*|*binary-exploitation*|*blind-ssrf*|*second-order-sql*) echo "WebAppSec	$s" ;;
    # --- SOC: detection / hunting / siem / monitoring / soar ---
    detecting-*|hunting-*|*siem*|*soc-*|*-soc-*|*soar*|*splunk*|*qradar*|*sigma*|*sysmon*|*-edr*|edr-*|*ueba*|*detection*|*alert-*|*-alert*|*log-source*|*-zeek*|*ids-*|*-ids*|*intrusion-detection*|*osquery*|*wazuh*|*crowdstrike*|*datadog*|*-monitoring*|*purple-team*|*atomic-red-team*|*threat-emulation*|*lateral-movement-detection*|*correlating-security-events*|*false-positive*|*fluentd*|*rsyslog*|*arkime*|*mitre-attack-coverage*|*file-integrity-monitoring*|*ebpf-security-monitoring*|*log-forwarding*|*windows-event-logging-for-detection*|*windows-defender*|*applocker*|*application-whitelisting*|*memory-protection*|*security-chaos-engineering*|*continuous-security-validation*|*attack-path-analysis*|*ai-model-prompt-injection*|*llm-guardrails*|*network-traffic-baselining*|*network-anomalies*|*dns-tunneling-detection*|*user-behavior-analytics*|*anomalous-authentication*|*insider-threat-behaviors*|*insider-threat-with-ueba*|*insider-data-exfiltration*) echo "SOC	$s" ;;
    # --- ThreatIntel ---
    *threat-intel*|*threat-actor*|*osint*|*misp*|*stix*|*taxii*|*darkweb*|*dark-web*|*-cti-*|*cti-*|*adversary-infrastructure*|*campaign*|*-ioc*|*ioc-*|*indicator*|*threat-feed*|*intelligence-lifecycle*|*shodan*|*spiderfoot*|*dnstwist*|*typosquatting-domains*|*paste-site*|*profiling-threat-actor*|*mapping-mitre-attack-techniques*|*attack-pattern-library*|*mitre-navigator*|*cyber-kill-chain*|*diamond-model*|*threat-landscape*|*ip-reputation*|*virustotal*|*malpedia*|*intelligence-platform*|*intelligence-reports*|*intelligence-sharing*|*intelligence-feeds*) echo "ThreatIntel	$s" ;;
    # --- MalwareAnalysis ---
    *malware*|*ghidra*|*reverse-engineering*|*deobfuscating*|*cuckoo*|*upx-unpacker*|*pe-studio*|*peepdf*|*pdfid*|*agent-tesla*|*-rat*|rat-*|*rootkit*|*bootkit*|*uefi*|*packed*|*any-run*|*-cape*|*dnspy*|*binwalk*|*firmware*|*covert-channels*|*scapy*|*malleable-c2*|*cobalt-strike-beacon-configuration*) echo "MalwareAnalysis	$s" ;;
    # --- Forensics -> IR ---
    *forensic*|*volatility*|*autopsy*|*disk-image*|*memory-dump*|*rekall*|*timeline*|*timesketch*|*plaso*|*prefetch*|*registry-for-artifacts*|*shellbag*|*amcache*|*-lnk*|*jump-list*|*-mft-*|*slack-space*|*file-carving*|*foremost*|*photorec*|*usb-device*|*browser-history*|*hindsight*|*outlook-pst*|*windows-artifact*|*eric-zimmerman*|*evidence*|*velociraptor*|*event-logs-artifacts*|*system-artifacts*|*persistence-mechanisms-in-linux*|*steganography*|*deleted-file*|*audit-logs-for-intrusion*|*web-server-logs-for-intrusion*|*office365-audit-logs*|*dns-logs-for-exfiltration*|*powershell-script-block-logging*|*powershell-empire-artifacts*|*windows-prefetch*) echo "IR	$s" ;;
    # --- IR ---
    *incident-response*|*-incident*|*incident-*|*ir-playbook*|*breach*|*eradicating*|*containing*|*post-incident*|*lessons-learned*|*patch-tuesday*|*ticketing-system*|*insider-threat-investigation*|*investigating-insider*|*compromise-investigation*|*volatile-evidence*|*triaging-security*) echo "IR	$s" ;;
    # --- IAM / PAM ---
    *-iam-*|*identity*|*okta*|*sailpoint*|*saviynt*|*cyberark*|*delinea*|*-pam*|pam-*|*privileged-access*|*privileged-account*|*privileged-session*|*-mfa*|*multi-factor*|*-sso*|sso-*|*saml*|*scim*|*oauth*|*ldap*|*passwordless*|*fido2*|*hardware-security-key*|*access-review*|*access-recertification*|*entitlement-review*|*just-in-time-access*|*role-mining*|*rbac-optimization*|*identity-governance*|*identity-verification*|*account-manipulation*|*service-account*|*zero-standing-privilege*|*active-directory-tiered*|*usb-device-control*) echo "IAM	$s" ;;
    # --- Pentest (offensive extras: AD attacks, network/wireless offense, recon) ---
    *exploiting*|*-attack-simulation*|*penetration*|*red-team*|*covenant*|*sliver*|*havoc*|*c2-infrastructure*|*kerberoast*|*dcsync*|*pass-the-ticket*|*pass-the-hash*|*bloodhound*|*active-directory-attack*|*active-directory-forest-trust*|*active-directory-bloodhound*|*active-directory-acl-abuse*|*active-directory-certificate-services*|*active-directory-penetration*|*active-directory-vulnerability*|*constrained-delegation*|*zerologon*|*nopac*|*eternalblue*|*ms17-010*|*smb-vulnerabilities*|*domain-persistence*|*social-engineering*|*physical-intrusion*|*wifi*|*wireless*|*aircrack*|*kismet*|*bluetooth*|*-iot-*|*iot-*|*packet-injection*|*arp-spoofing*|*vlan-hopping*|*man-in-the-middle*|*ssl-stripping*|*hash-cracking*|*hashcat*|*lazagne*|*credential-access-with*|*initial-access*|*lateral-movement-with-wmiexec*|*fuzzing*|*aflplusplus*|*reconnaissance*|*subdomain-enumeration*|*dns-enumeration*|*cryptographic-audit-of-application*|*thick-client*|*ipv6-vulnerabilities*|*bgp-hijacking*) echo "Pentest	$s" ;;
    # --- NetworkSecurity (defensive network + zero trust network) ---
    *zero-trust*|*ztna*|*beyondcorp*|*microsegmentation*|*segmentation*|*-vlan*|vlan-*|*firewall*|*pfsense*|*palo-alto*|*network-access-control*|*-nac*|*cisco-ise*|*intrusion-prevention*|*next-generation-firewall*|*-bgp-*|bgp-*|*rpki*|*software-defined-perimeter*|*tailscale*|*zscaler*|*prisma-access*|*nextdns*|*browser-isolation*|*device-posture*|*identity-aware-proxy*|*google-iap*|*hashicorp-boundary*|*network-traffic-analysis*|*network-packet-capture*|*network-flow-data*|*netflow*|*conduit-security*) echo "NetworkSecurity	$s" ;;
    # --- VulnManagement ---
    *vulnerabilit*|*nessus*|*openvas*|*insightvm*|*greenbone*|*-cvss*|*epss*|*-cve-*|*ssvc*|*-kev*|*scanning-infrastructure*|*asset-criticality*|*attack-surface-management*|*agentless-vulnerability*|*patch-management*) echo "VulnManagement	$s" ;;
    # --- Compliance / Governance / Privacy / DLP ---
    *compliance*|*soc2*|*nist-csf*|*iso-27001*|*pci-dss*|*gdpr*|*privacy*|*data-loss-prevention*|*-dlp*|dlp-*|*purview*|*audit-preparation*|*cis-benchmark*|*data-classification*|*data-subject*) echo "Compliance	$s" ;;
    # --- Deception ---
    *honeypot*|*honeytoken*|*canary*|*decoy*|*deception*) echo "SOC	$s" ;;
    # --- Backup / Recovery -> IR ---
    *backup*|*recovery*|*disaster*) echo "IR	$s" ;;
    # --- доборы ---
    *command-and-control-communication*|*malicious-url*|*network-traffic-with-wireshark*|*threat-hunt-hypothesis*|*threat-hunting-with-yara*) echo "SOC	$s" ;;
    *open-source-intelligence*) echo "ThreatIntel	$s" ;;
    *devsecops-security-scanning*|*image-provenance-verification*) echo "CI-CD	$s" ;;
    *google-workspace-admin-security*) echo "IAM	$s" ;;
    *hardware-security-module-integration*) echo "Cryptography	$s" ;;
    *aqua-security*) echo "Docker	$s" ;;
    *vault*|*secrets-management*) echo "Cloud	$s" ;;
    *threat-modeling*) echo "VulnManagement	$s" ;;
    *privilege-escalation-assessment*|*privilege-escalation-on-linux*|*nmap*|*security-headers-audit*|*cors-misconfiguration*) echo "Pentest	$s" ;;
    # --- остальное ---
    *) echo "?	$s" ;;
  esac
}

while IFS= read -r line; do
  [ -z "$line" ] && continue
  route "$line"
done < "$IN" | sort

echo >&2
echo "Впишите нужные имена в script-rules/keep/*.txt, затем: bash 3.stage.sh" >&2
