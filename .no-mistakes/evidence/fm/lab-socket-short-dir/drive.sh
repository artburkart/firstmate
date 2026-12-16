set -u
cd {run-worktree}
. bin/fm-herdr-lab.sh
R=$(mktemp -d /tmp/fm-live-root-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.XXXXXX)
export FM_HERDR_LAB_STATE_DIR=$R/state; mkdir -p $FM_HERDR_LAB_STATE_DIR
REAL=$R/realcfg; mkdir -p $REAL/herdr $REAL/other $REAL/.hidden $REAL/..dots
echo a>$REAL/other/config.yaml; echo b>$REAL/.hidden/h; echo c>$REAL/..dots/d
mv $REAL $R/cfgdir; REAL=$R/cfgdir
export XDG_CONFIG_HOME=$REAL
N=fm-lab-livecheck
echo "== S1 prepare with symlinked long root"
fm_herdr_lab_short_prepare $N; echo rc=$?
D=$(fm_herdr_lab_short_dir $N); echo "dir=$D"; echo "mode/owner: $(stat -c '%a %u' $D) me=$(id -u)"
ls -la $D
cat $D/other/config.yaml $D/.hidden/h $D/..dots/d
echo "== S2 extra files + subdirs, then cleanup"
mkdir -p $D/sub/deep; echo x>$D/sub/deep/f; echo y>$D/stray; mkdir $D/.hid2
fm_herdr_lab_short_cleanup $N; echo rc=$?
[ ! -e $D ] && [ ! -e "$(fm_herdr_lab_short_record $N)" ] && echo removed-all
ls -A $REAL $REAL/herdr
echo "== S3 retry after partial removal (dir gone, record remains)"
fm_herdr_lab_short_prepare $N; D=$(fm_herdr_lab_short_dir $N)
rm -rf $D
fm_herdr_lab_short_cleanup $N; echo rc=$?
[ ! -e "$(fm_herdr_lab_short_record $N)" ] && echo record-cleared
echo "== S4 partial: herdr link removed, dir remains"
fm_herdr_lab_short_prepare $N; D=$(fm_herdr_lab_short_dir $N); echo z>$D/stray
unlink $D/herdr
fm_herdr_lab_short_cleanup $N; echo rc=$?
ls -d $D 2>&1; ls "$(fm_herdr_lab_short_record $N)" 2>&1
echo "== S4b retry"
fm_herdr_lab_short_cleanup $N; echo rc=$?
ls -d $D 2>&1; ls "$(fm_herdr_lab_short_record $N)" 2>&1
rm -rf $R
