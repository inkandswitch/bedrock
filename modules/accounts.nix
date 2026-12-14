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
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAQ+bzC5KE2VogJR2Dka8cT+Hq27r3R3mHtBjKKI6nUkGI+V3EJ/D3ziGWbDOAEHnz3DchXUNz6DKnnE4i5WRzUQ7HV+3yQE0Lx/6l2uZO3tTrZf7TQBWYzp15zgr45JJvIJLRrZhGyVD+yYxpcIN7AC0Yfh+YAwd9mdzWByJnQnkXt9w93VEc0XvOlBW0+4aWlkSyX32d84DQko5iwvr9momJmgshzxodE61k+nx5Ut0bqGmUucI3lxgelJsk+dTUCntb17znHYyXpsxjex9LsrzcKvO5FwcStrevMQM6kAnDr7U2ULCEhMSbSDSp+f3ogM8Q85K1zgVQn8jkZMGhpaOCH5XIXUm4Z6me5NM3ehnTOoDlAoGzZ4HdCVsZApE/PdDXHzKYqKbBasM0zO/UaciYxxvDWt8FSy422cPPTllU53K/69XQn1GGhslibHfIeNZm1AYHwFAZon1+rgN/l/HhCT53FT5PmyvB8Kf5br2sDrm4DLwnXGlcIL/FpzsDAnS4QlaNB9DziEAg7GfXcyCCmlWuFI7x9/ggpDsn98j9ZimnMDsd6/tfXvx8mTcqaQMXDPsPufQN+WO9P88xQtDyYinnYmUE78AsCQa2bWhJhIdJDAQpflD0ardW0hlwWPucWZgU4KNdkGIj2KozMFOgUNjS4xqeHTOqZD/TtXbQcas5c/MqYUW8qqNUEhVw7U0z+8ym6XH+eNqrsgfPHSbqio0cCLauEslTzIestr+3cSjRsv6vcPWhna4gSQYIAjD8xsFlGJw00sXihLMSUVi2qndkB1yn78kLlw4qGj/R4EQg4rJmqiEwlw+Wuv7jHdMRqbgey/iCfZWtPKoc/3W3A2fzs513OSSKRIb10UXBSoa/0vS1QIhj3vnCkAjdQm+ut9++pI7ycvLIEH3ep589fFNTQq4I69CjcMicEmrZdVTb0l4/qh5WulhP20QScEeTomEOhih9zi7y2zLEvezcqzcRGEnN1SvDrELy4bGm0i4NBqlRxB1nD7HqY+2gymm9YKd/d/XTuh5R7Kf4Mn6KMM+r99rRHpjfHLNooX8Y46bd6DT9CppxEMTPDfERYEV+iLQqQoAGVioj055qI+cKs9aDu7A0sLUwdV+luKMQLK0qLkgGAnhdACHEvActC38KV03VSEsVr1KnjZaZICfO/MeLDotK/Fs2yxUEsQwite5q35L24WvTWSolwj7UNOkgXTmN8tGArxIa/dmRPPMX6BfGE3nYwLe1L4V6127zjQB1uxKK98Rht5kgCOC8dKbFk/vdgo0/b5I9nP+die4MDiIFOywjJWXVkN6ziGaLugGTdeD67lPebTkWYca02EBPP2K1T9KSSyENyW2PhEZOH4vw28mZbgyqi3Qr4Abyn2A5slS0+V6YozItTFoKKiAVQucm12CaRlBc/+iRxMZcCLlipO+dPQ8x+kQPHTVJdEpLL3vsP49tFpVuEja7TTHn5QapPyebINZA6S+FBUwamjmfjV6xS7WNSZJOB5iPUOJyzUppVRT0hTyOvvkKD3H3S1TFBEy9cG5PDBTA/Yq1aKqPNZSLpiP21Pe6077ZdTASTEnu2Pb5icScLy+lqqwQ1DYbcSMqYIOmH3GuVnTkmEynWLDez4DB8LCCqxMctslLu0IkcvSKN8aKdV5d/up1oPTv/bOhinw5WgNuj4+YvCKlhAz/1YNZeyc57Pkrr+UF1W2qvZsC64lmilWYorWZKrmfc2+Nl7Qs4H5tlv3tagA/3MUkGPzVkvULFQRXmeI50j9s4N1NJDiywHS0 brooklyn@inkandswitch.com"      ];
    };

    alexjg = {
      name  = "Alex Good";
      email = "alex@inkandswitch.com";
      shell = pkgs.zsh;
      keys  = [
        "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAFy0PT+ewF4xtG1htiKz6nkp0crMCbHbDGdPn2q7cyFtuUg0fnlatQxRNnlCzSnAUIjCNS9UIrcJ9gBZCR5ebw/oV8NgeoZJoPiwRZHcRrOmF4baoZ562PwQte7xMOj0YzghFGOgBP4RMtN7buyo0wuiXB9Kz17WCx3r4GY5W0jqQhs4ZRkBJoduzALZauN5x9SDNBqEiW1ddzV90dgt+R7tWueXw9cP11yFmAY9jERpJOT3h5qW6DeZZDSgpXQmgxUXLnl3Scrya2GCCQoHmMayY4OgIPgLiMhwvcpiGjLTjruQTMYYCVEvf2/b68DYUuiYvePGoRGTbnS8JK2Y6LsCHPM89k5RvU768dXWX+MwglpJ7z6J1Z6KbWowbpOBGiZScXMLce33H2xb4apOqVHac9hTEwy4Bkn857Mf+BseI2eA0Ln7mrEeqcXe643sOwGX3A5PJ2QE+O5onwnWhZpLHuulnfFxLbdGKK4PRy+QgoSZvoIDIYbQ6aitRBVTGhP3r2AYcP965N2FVHZx7B+XRMu6WtxqCUU9t8p5a0tAWmpmKVVLouWzbv156ad4QdhUXOS8OYA90kRLvS8Zj4A1Ue8HiVDRBdcnQI5Z0YI+vKKl/0RZtZCJ3mtNcSVgObxvEUk3lKXQOi/SHoTFuYyhzk59NtLMvl/8hMXnuWnBRSD6DDuZ3bT49iT4JyO6FTMuI/3XaDluhpVJOpA760k+Fp6GJ2CD9BdpTiLBrPnkKN4tl/plB7Hoisaxh760jHhqohGuuBH/YOTwSuEB+WCbquGetMvA6giFhfuIceqsm6REUVIE/QF/tNPNzkf5hPe3iv15IozbcJSh5qwKB5oxWGosvgq8GGZ4ajZj4oJwFLvvESEvQsdc7j5WF76ZnwcExK3jcXaR4fn8c48ybsDZRZEbD4moFQGySqOdkiX16haoQhkfv5wBHAYjjqeIUlJ9qxrBpjMqdSW5c+gpVED0Mrlu51RytDpVJ+9LRM4/xG0j28wplWotvRLwXJRul637AcK/zdDd7bPO0IsLRIAxym1DBQPTiN5yrJSwpxneBcoFFFruYCyGrUTAO5/8K5MJLVw5HzDmxupiZRA0/euo9U8D58sE6CQe0y51zwqlToOT7f/SvdX3ZROxEuKZt4mzM3G75TZgUxtZelMh6aHfHJHAkQv94evgyxH4sEFO5Axj01ztFF9Gcf9JWMLT/YjPxEi+BBTWnROH8AQJKZN1vcJsTs96Cfuzb/7CZtNx02c6vjxRI38RNQsszSfpp9QJZpSWrfP95VwPpBTddbtu0wvBFYgKzv9g796RAj5GGAi3tursd4y+D5LYEEx3Zcf5DdcOu1rKhuR5qH2j9XN6B0DqtCJogzNpYG/Xk/LjRDeYQLuYrCmYhfmJugDozFJu6Rc4aO1d+ywSFoTiqloC6h/ha1J62gte0oOTR7dh2Fd6A0N3BdauGQhs4QKjCeQZiydSZe0MypXq1oyCkYyyMc7P8pM7iMsoPFya3gvdH348MCDVIjhH55UfqB4I9gBYRw3szDQXfry8o4lxQis4WlVwsfACRinLCtxEy0iZSxi+Cf83+amIp7XNSbV8h2GXd+zqr2D4FF98o1BEq4F/FBygymmT72l4ylF27KVHSfcfLGqzlwVs3aisXdW8thaOJQUwY4IpM+p13fxtcLhJglYCtNHh8i6THn2LDfCJgXRvVG53trSpgaxRKROUG8xLkFXH5MMYxObdftbUY9mbusvbnEIbalK/nRP7ikhtknI4lsisIHHI/3t3V5I61 deskpattern"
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
        "ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBCBbABpwbM/WVY2b0W2If2OPtNrwY241g1TLA3zhLhHfjgulpemRsksMDUgABhnFC7zsKEqaz4y3SdoqNOHAn51oXponz9hdrxmtYhfDGWJ+w6ooc+OALkW0pELR/qDRlQ== chee@inkandswitch.com"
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
