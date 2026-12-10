# Base set of human accounts, shared by every host.
#
# Hosts can add more by setting `bedrock.accounts.<user>` in their own
# module; the option is an attrset so definitions merge.
{ pkgs, ... }:
{
  bedrock.accounts = {
    expede = {
      name  = "Brooklyn Zelenka";
      email = "brooklyn@inkandswitch.com";
      shell = pkgs.fish;
      keys  = [
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAQ+bzC5KE2VogJR2Dka8cT+Hq27r3R3mHtBjKKI6nUkGI+V3EJ/D3ziGWbDOAEHnz3DchXUNz6DKnnE4i5WRzUQ7HV+3yQE0Lx/6l2uZO3tTrZf7TQBWYzp15zgr45JJvIJLRrZhGyVD+yYxpcIN7AC0Yfh+YAwd9mdzWByJnQnkXt9w93VEc0XvOlBW0+4aWlkSyX32d84DQko5iwvr9momJmgshzxodE61k+nx5Ut0bqGmUucI3lxgelJsk+dTUCntb17znHYyXpsxjex9LsrzcKvO5FwcStrevMQM6kAnDr7U2ULCEhMSbSDSp+f3ogM8Q85K1zgVQn8jkZMGhpaOCH5XIXUm4Z6me5NM3ehnTOoDlAoGzZ4HdCVsZApE/PdDXHzKYqKbBasM0zO/UaciYxxvDWt8FSy422cPPTllU53K/69XQn1GGhslibHfIeNZm1AYHwFAZon1+rgN/l/HhCT53FT5PmyvB8Kf5br2sDrm4DLwnXGlcIL/FpzsDAnS4QlaNB9DziEAg7GfXcyCCmlWuFI7x9/ggpDsn98j9ZimnMDsd6/tfXvx8mTcqaQMXDPsPufQN+WO9P88xQtDyYinnYmUE78AsCQa2bWhJhIdJDAQpflD0ardW0hlwWPucWZgU4KNdkGIj2KozMFOgUNjS4xqeHTOqZD/TtXbQcas5c/MqYUW8qqNUEhVw7U0z+8ym6XH+eNqrsgfPHSbqio0cCLauEslTzIestr+3cSjRsv6vcPWhna4gSQYIAjD8xsFlGJw00sXihLMSUVi2qndkB1yn78kLlw4qGj/R4EQg4rJmqiEwlw+Wuv7jHdMRqbgey/iCfZWtPKoc/3W3A2fzs513OSSKRIb10UXBSoa/0vS1QIhj3vnCkAjdQm+ut9++pI7ycvLIEH3ep589fFNTQq4I69CjcMicEmrZdVTb0l4/qh5WulhP20QScEeTomEOhih9zi7y2zLEvezcqzcRGEnN1SvDrELy4bGm0i4NBqlRxB1nD7HqY+2gymm9YKd/d/XTuh5R7Kf4Mn6KMM+r99rRHpjfHLNooX8Y46bd6DT9CppxEMTPDfERYEV+iLQqQoAGVioj055qI+cKs9aDu7A0sLUwdV+luKMQLK0qLkgGAnhdACHEvActC38KV03VSEsVr1KnjZaZICfO/MeLDotK/Fs2yxUEsQwite5q35L24WvTWSolwj7UNOkgXTmN8tGArxIa/dmRPPMX6BfGE3nYwLe1L4V6127zjQB1uxKK98Rht5kgCOC8dKbFk/vdgo0/b5I9nP+die4MDiIFOywjJWXVkN6ziGaLugGTdeD67lPebTkWYca02EBPP2K1T9KSSyENyW2PhEZOH4vw28mZbgyqi3Qr4Abyn2A5slS0+V6YozItTFoKKiAVQucm12CaRlBc/+iRxMZcCLlipO+dPQ8x+kQPHTVJdEpLL3vsP49tFpVuEja7TTHn5QapPyebINZA6S+FBUwamjmfjV6xS7WNSZJOB5iPUOJyzUppVRT0hTyOvvkKD3H3S1TFBEy9cG5PDBTA/Yq1aKqPNZSLpiP21Pe6077ZdTASTEnu2Pb5icScLy+lqqwQ1DYbcSMqYIOmH3GuVnTkmEynWLDez4DB8LCCqxMctslLu0IkcvSKN8aKdV5d/up1oPTv/bOhinw5WgNuj4+YvCKlhAz/1YNZeyc57Pkrr+UF1W2qvZsC64lmilWYorWZKrmfc2+Nl7Qs4H5tlv3tagA/3MUkGPzVkvULFQRXmeI50j9s4N1NJDiywHS0 brooklyn@inkandswitch.com"
        # TEMPORARY break-glass fallback; remove once ML-DSA login is verified.
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOmJy3W56uqJjXGCHYOSJkLw+Ae/SgtF8B0qtjcDxtXp"
      ];
    };

    alexjg = {
      name  = "Alex Good";
      email = "alex@inkandswitch.com";
      shell = pkgs.zsh;
      keys  = [
      ];
    };

    alexwarth = {
      name  = "Alex Warth";
      email = "alexwarth@inkandswitch.com";
      shell = pkgs.zsh;
      keys  = [
      ];
    };

    chee = {
      name  = "Chee Rabbits";
      email = "chee@inkandswitch.com";
      shell = pkgs.zsh;
      keys  = [
      ];
    };

    john = {
      name  = "John Mumm";
      email = "jtfmumm@inkandswitch.com";
      shell = pkgs.bash;
      keys  = [
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBDZkkmnoLd74qLNu5lAxTSv1qGA/c79FdPUbm1Gd0izLuWD2y2KUCaq0lio4mvGMwC+OKEfOlyEKyk98X9G0ZUggdJZQAwIgZjS0RI081fs73VOwq9tW7RY8PLz16iANlg== jtfmumm@inkandswitch.com"
      ];
    };

    pvh = {
      name  = "Peter van Hardenberg";
      email = "pvh@inkandswitch.com";
      shell = pkgs.zsh;
      keys  = [
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBBQeuGJBZkha7PB/BWZudQR8BJpBK4cDqyqDXnfvRfqTW+BWhxzRQnFGBxnoCSkx39I7M/18VwE3Q8w/JeW+9px41pkAMLCD23ASGNnnnlVBEdiOL2FVF4nEWzUrdZ+x+Q== pvh@inkandswitch.com"
      ];
    };
  };
}
